/* Adapted from "Source Code/5. Research Question 2.sas" (list of movies
   at/above the upper quartile of rating, gender breakdown of raters, and a
   regression of average rating on release year).
   Original reads ratings.dat / users.dat / movies.dat (MovieLens-1M format)
   via INFILE from a SAS Studio home path
   (/home/u47506320/sasuser.v94/Assignment/...) that only exists on the
   author's own SAS Studio account. Swapped INFILE for inline DATALINES
   carrying a small sample in the same field layout, using "~" as a
   single-character stand-in delimiter for the sample rows (Jenner's
   handling of the original "::" multi-character DLMSTR list-input
   delimiter is still being fixed upstream).
   The merge logic, PROC MEANS quartile stats, the PROC SQL upper-quartile
   query, the year-extraction DATA step and PROC REG are unmodified from
   the original.
*/

data ratings;
	infile datalines dlm='~';
	input UserID MovieID Rating TimeStamp;
	datalines;
1~1~5~978300760
1~2~3~978300761
2~1~4~978298413
2~3~5~978298500
3~2~4~978294282
3~3~4~978294300
4~1~5~978294300
4~4~2~978294312
5~4~4~978824268
5~5~5~978824291
6~5~4~978824300
6~1~5~978824310
1~6~5~978300770
2~6~4~978298420
3~7~4~978294310
4~7~5~978294320
;
run;

proc sort data=ratings;
	by MovieID;
run;

*read the users file;

data users;
	infile datalines dlm='~';
	length ZipCode $ 10;
	input UserID Gender $ Age Occupation ZipCode $;
	datalines;
1~F~1~10~48067
2~M~56~16~70072
3~M~25~15~55117
4~M~45~7~02460
5~F~25~20~55455
6~F~35~9~10001
;
run;

*read the movies file;

data movies;
	infile datalines dlm='~';
	length name $ 90 Genre $ 50;
	input MovieID Name $ Genre $;
	datalines;
1~Toy Story (1995)~Animation|Children's|Comedy
2~Jumanji (1995)~Adventure|Children's|Fantasy
3~Heat (1995)~Action|Crime|Thriller
4~Sabrina (1995)~Comedy|Romance
5~Braveheart (1995)~Action|Drama|War
6~GoldenEye (1995)~Action|Adventure|Thriller
7~Sense and Sensibility (1996)~Drama|Romance
;
run;

***********************************************************************************************
*Merging of datasets ratings and movies;

data ratingsMovie;
	merge ratings movies;
	by MovieID;
run;

***********************************************************************************************;
*median, 1st Quartile, 3 Quartile and std dev of rating;

proc means data=ratings median q1 q3 stddev;
	var rating;
run;

*List of movies that fall under the upper quartile of the ratings;
proc sql;
	create table ratingsSorted as select Distinct (Name), MovieID , avg(rating) as
		average_rating, count (distinct UserID) as Number_of_Users_who_rated from
		ratingsMovie group by MovieID having avg(rating) ge 4;
	*order by movieID;
quit;

proc print data=ratingsSorted;
run;

***********************************************************************************************
*Merging all 3 db;
*Redundant data of all movies ge 4;

proc sql;
	create table ratingsCombined as select Name, UserID, MovieID, avg(rating) as
		average_rating from ratingsMovie group by MovieID having avg(rating) ge 4;
quit;

*Sorting ratingsCombined by UserID;

proc sort data=ratingsCombined;
	by UserID;
run;

*Merging db ratingsCombined and Users;

data movieCombined;
	merge ratingsCombined Users;
	by UserID;
run;

***********************************************************************************************

*Subquestion: Gender breakdown of the users who rated the movies that averaged more than 4.0

*Pie Chart Representation;
goptions reset=all border;
title 'Gender breakdown by User Ratings*';
footnote '*Users who had rated the movies that had an average rating of greater than or equal to 4';
proc gchart data=movieCombined(where=(gender='F' or gender='M'));
	pie gender / percent=inside plabel=(height=20pt) slice=inside;
	run;
quit;

*Extract the year value from the dataset & convert it to a numeric val;

data ratingsSorted;
	set ratingsSorted;
	Year=scan (name, -1);

	YearNum=input(Year, 8.);
	drop Year;
	rename YearNum = Year;
run;

*Run a regression model for the average rating * year;

proc reg data=ratingsSorted;
	model average_rating=Year;
	run;
