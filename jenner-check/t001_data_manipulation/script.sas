/* Adapted from "Source Code/3. DataManipulation.sas".
   Original reads movies.dat / ratings.dat / users.dat (MovieLens-1M format,
   "::"-delimited) via INFILE from a SAS Studio home path
   (/home/u47506320/sasuser.v94/Assignment/...) that only exists on the
   author's own SAS Studio account. Swapped INFILE for inline DATALINES
   carrying a small sample in the same field layout, using "~" as a
   single-character stand-in delimiter for the sample rows (Jenner's
   handling of the original "::" multi-character DLMSTR list-input
   delimiter is still being fixed upstream); everything after that — the
   genre-splitting DO loop, the YEAR extraction from the title, and the
   three-way MERGE — is unmodified from the original.
*/

/** movies DATA Manipulation **/
*step 1: orginal file, used for loading and not edit;
data movies;
infile datalines dlm='~';
length name $ 90 Genre $ 50;
input MovieId Name $ Genre $;
datalines;
1~Toy Story (1995)~Animation|Children's|Comedy
2~Jumanji (1995)~Adventure|Children's|Fantasy
3~Grumpier Old Men (1995)~Comedy|Romance
4~Heat (1995)~Action|Crime|Thriller
5~Sabrina (1995)~Comedy|Romance
6~GoldenEye (1995)~Action|Adventure|Thriller
7~American President, The (1995)~Comedy|Drama|Romance
8~Casino (1995)~Drama|Thriller
9~Sense and Sensibility (1995)~Drama|Romance
10~Braveheart (1995)~Action|Drama|War
;
run;

*step 2 : results;
data main_movies;
set movies;
array g $15 g1-g5 ;
do i=1 to dim(g);
g{i} = scan(Genre, i, '|');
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

/** loading RATINGS Dataset **/
data main_ratings;
infile datalines dlm ='~';
input UserID MovieID Rating TimeStamp;
datalines;
1~1~5~978300760
1~4~4~978300761
2~2~3~978298413
2~10~4~978298500
3~3~2~978294282
3~6~5~978294300
4~7~4~978294300
4~9~3~978294312
5~5~5~978824268
5~8~4~978824291
;
run;


/* loading Users Dataset */
data main_users;
infile datalines dlm='~';
length ZipCode $ 10;
input UserID Gender $ Age Occupation ZipCode $;
datalines;
1~F~1~10~48067
2~M~56~16~70072
3~M~25~15~55117
4~M~45~7~02460
5~M~25~20~55455
;
run;

*Sort ratings dataset;

proc sort data=main_ratings;
	by MovieID;
run;

*Merge ratings and movies;

data movieRatings;
	merge main_ratings main_movies;
	by MovieID;
run;

*Sort movieRatings dataset;

proc sort data=movieRatings;
	by UserID;
run;

*Merge movieRatings and User dataset;

data MovieCombined;
	merge movieRatings main_users;
	by UserID;
run;

proc print data=MovieCombined;
run;
