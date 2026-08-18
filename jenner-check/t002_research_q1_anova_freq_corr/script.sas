/* Adapted from "Source Code/4. Research Question 1.sas" (correlation
   between movie ratings and age groups).
   Original reads ratings.dat / movies.dat / users.dat (MovieLens-1M
   format) via INFILE from a SAS Studio home path
   (/home/u48446390/ahmed/...) that only exists on the author's own SAS
   Studio account. Swapped INFILE for inline DATALINES carrying a small
   sample in the same field layout, using "~" as a single-character
   stand-in delimiter for the sample rows (Jenner's handling of the
   original "::" multi-character DLMSTR list-input delimiter is still
   being fixed upstream).
   This bundle keeps the load -> genre-split -> merge -> ANOVA -> FREQ ->
   CORR portion of the script, which is self-contained and unmodified in
   logic. The remainder of the original file (a second ANOVA against a
   main.comb dataset and a genre-by-age-group breakdown against
   main.ag1..main.ag56) depends on WORK/LIBNAME state built up across a
   different script in the same SAS Studio session and isn't reproducible
   standalone, so it's left out of this bundle.
   The MEANS statement's original "plots=none" fragment is also dropped
   here (Jenner's handling of PLOTS= on PROC GLM's MEANS statement is
   still being fixed upstream); the substantive options on that
   statement, hovtest=levene and welch, are unchanged.
*/

/* READ RATINGS DATASET*/
data ratings;
	infile datalines dlm='~';
	input UserID MovieID Rating TimeStamp;
	datalines;
1~1~5~978300760
1~2~4~978300761
2~2~3~978298413
2~3~4~978298500
3~1~2~978294282
3~4~5~978294300
4~3~4~978294300
4~5~3~978294312
5~4~5~978824268
5~1~4~978824291
6~2~5~978824300
6~5~5~978824310
;
run;

*READ MOVIES DATASET;
data movies;
infile datalines dlm='~';
length name $ 90 Genre $ 50;
input MovieId Name $ Genre $;
datalines;
1~Toy Story (1995)~Animation|Children's|Comedy
2~Jumanji (1995)~Adventure|Children's|Fantasy
3~Heat (1995)~Action|Crime|Thriller
4~Sabrina (1995)~Comedy|Romance
5~Braveheart (1995)~Action|Drama|War
;
run;

*MANIPULATING MOVIES DATASET AND SPLITTING GENRE;
data movies2;
set work.movies;
array g $15 g1-g5 ;
do i=1 to dim(g);
g{i} = scan(Genre, i, '|'); /* Splitting Genre*/
if g{1} in ('Action', 'Adventure', 'Animation', "Children's", 'Comedy', 'Crime', 'Documentary', 'Drama', 'Fantasy', 'Film-Noir', 'Horror',
			'Musical', 'Mystery', 'Romance', 'Sci-Fi', 'Thriller', 'War', 'Western')
				then do;
					g{i} = g{i};
					end;
end; /* seperate genres individually*/
Year = scan (name, -1);/*extract the years of the movies*/
Year = compress(Year, '()');
X=_n_;
drop i x ;
run;

*READ USERS;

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



/* Sort Rating dataset*/

proc sort data=work.ratings;
by UserID;
run;
/* Sort users dataset/*/

proc sort data=work.users;
by UserID;
run;

/* combine ratings and users datasets*/
data userratings;
merge work.ratings work.users;
by UserID;
run;

* sorting userRatings dataset to allow us to combine it with Movies;
proc sort data=work.userratings;
by MovieId;
run;

/* combine the sorted usersRatings with movies*/
data usermovieratings;
merge work.userratings work.movies2;
by MovieID;
drop TimeStamp ZipCode Gender Occupation Genre name Year; /*drop those which u felt is not in use*/
run;



*****************************************************************************************************;
*Running ANOVA test for UsersRating dataset;

Title "ANOVA test for Ratings and Age Groups";
ods noproctitle;
ods graphics / imagemap=on;

proc glm data=WORK.USERRATINGS plots(only)=(boxplot
		diagnostics);
	class Age;
	model Rating=Age;
	means Age / hovtest=levene welch;
	lsmeans Age / adjust=tukey pdiff alpha=.05 plots=(meanplot diffplot);
	run;
quit;


*Finding the Frequency of users and movie ratings using PROC FREQ;
proc freq data=userratings;
	tables age * rating;
run;

*Generating Correlation test for userRatings;

PROC CORR DATA=work.userratings;
    VAR Age;
    WITH Rating;
RUN;
