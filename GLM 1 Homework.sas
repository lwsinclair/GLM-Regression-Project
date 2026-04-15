libname IPEDS '~/IPEDS';

options fmtsearch=(IPEDS);
 
/*QUESTION 1**/

proc sql;

	create table GradRates as

		select Grads.UnitID, Grads.Total/Cohort.Total as GradRate

		from ipeds.Graduation(where=(group contains 'Completers')) as Grads

				inner join

		 	ipeds.Graduation(where=(group contains 'Incoming')) as Cohort

		  on Grads.UnitID eq Cohort.UnitID

	; 

quit;
 
/**Checking class number for 'Not applicable'**/

proc format lib=IPEDS fmtlib;

	select cbsatype;

run;
 
proc sql;

	create table MetroMerged as	

		select ch.UnitID, GradRate, cbsatype, tuition2/1000 as tuition1k

		from ipeds.characteristics as ch inner join ipeds.tuitionandcosts as t 

					on ch.UnitID eq  t.UnitID

			inner join GradRates as gr on t.unitId eq gr.unitID

		where cbsatype ne -2

	;

quit;
 
proc freq data=MetroMerged;

	table cbsatype;

run;
 
/**Center data??**/

proc stdize data=MetroMerged out=MetroMergedCentered method=mean;

	var tuition1k;

run;
 
/**additive**/

ods graphics off;

proc glm data=MetroMergedCentered;

	class cbsatype;

	model GradRate = cbsatype tuition1k / solution;

	lsmeans cbsatype / diff=all lines;

run;
 
/**Cross product**/

ods graphics off;

proc glm data=MetroMergedCentered;

	class cbsatype;

	model GradRate = cbsatype|tuition1k / solution;

run;
 
 
/**QUESTION 2**/
 
proc contents data=ipeds.characteristics;

run;
 
proc format lib=IPEDS fmtlib;

	select locale;

run;
 
proc sql;

	create table locMerged as	

		select 

			case 

				when locale between 11 and 13 then 'City'

				when locale between 21 and 23 then 'Suburb'

				when locale between 31 and 33 then 'Town'

				when locale between 41 and 43 then 'Rural'

				else 'none'

			end 

		as loc,

		   ch.UnitID, GradRate, tuition2/1000 as tuition1k

		from ipeds.characteristics as ch inner join ipeds.tuitionandcosts as t 

					on ch.UnitID eq  t.UnitID

			inner join GradRates as gr on t.unitId eq gr.unitID

	;

quit;
 
proc freq data=locMerged;

	table loc;

run;
 
proc stdize data=locMerged out=locMergedCentered method=mean;

	var tuition1k;

run;
 
/**Additive model**/

ods graphics off;

proc glm data=locMergedCentered;

	class loc;

	model GradRate = loc tuition1k / solution;

	lsmeans loc / lines adjust=tukey;

run;
 
/*Cross product**/

ods graphics off;

proc glm data=locMergedCentered;

	class loc;

	model GradRate = loc|tuition1k / solution;

run;
 
/**QUESTION 3**/

proc format lib=IPEDS fmtlib;

	select hloffer;

run;
 
proc sql;

	create table hlMerged as	

		select 

			case 

				when hloffer between 1 and 6 then "Below Master's"

				when hloffer between 7 and 8 then "Master's with no Doctoral"

				when hloffer eq 9 then 'Doctoral'

				else 'none'

			end 

		as hloffersub,

		   ch.UnitID, GradRate, tuition2/1000 as tuition1k

		from ipeds.characteristics as ch inner join ipeds.tuitionandcosts as t 

					on ch.UnitID eq  t.UnitID

			inner join GradRates as gr on t.unitId eq gr.unitID

	;

quit;
 
proc freq data=hlMerged;

	table hloffersub;

run;
 
proc stdize data=hlMerged out=hlMergedCentered method=mean;

	var tuition1k;

run;
 
/**Additive model**/

ods graphics off;

proc glm data=hlMergedCentered;

	class hloffersub;

	model GradRate = hloffersub tuition1k / solution;

	lsmeans hloffersub / lines adjust=tukey;

run;
 
proc means data=hlMergedCentered min q1 median q3 max;

	class hloffersub;

	var tuition1k;

	ways 0 1;

run;
 
/**Cross product**/

ods graphics off;

proc glm data=hlMergedCentered;

	class hloffersub;

	model GradRate = hloffersub|tuition1k / solution;

	lsmeans hloffersub / lines adjust=tukey;

	lsmeans hloffersub / at tuition1k=-8 lines adjust=tukey;

	lsmeans hloffersub / at tuition1k=-6 lines adjust=tukey;

	lsmeans hloffersub / at tuition1k=-3 lines adjust=tukey;

run;
 
/**QUESTION 4**/

proc sql;

	create table mergedOL as 

		select hl.unitID, hloffersub, hl.GradRate, loc

		from (hlMerged as hl inner join locMerged as l 

			on hl.unitID eq l.unitID)

	;

quit;
 
proc freq data=mergedOL;

	tables hloffersub loc;

run;
 
 
/**Additive model**/

ods graphics off;

proc glm data=MergedOL;

	class hloffersub loc;

	model GradRate = hloffersub loc / solution;

	lsmeans hloffersub / lines adjust=tukey;

	lsmeans loc / lines adjust=tukey;

run;
 
/**Cross product**/

ods graphics off;

proc glm data=MergedOL;

	class hloffersub loc;

	model GradRate = hloffersub|loc / solution;

	lsmeans hloffersub*loc / lines adjust=tukey;

run;
 
/*QUESTION 5**/
 
proc format lib=IPEDS fmtlib;

	select arank;

run;
 
proc contents data=ipeds.salaries;

run;
 
proc sql;

	create table sal as

		select salaries.unitid, rank, mean(sa09mot, sa09mct) as AvgSalary format=dollar12.2

		from ipeds.salaries

		where rank eq 7

	;

quit;
 
proc sql;

	create table mergedSalaries as

		select s.unitid, AvgSalary, hl.hloffersub, hl.GradRate, hl.tuition1k

		from hlMerged as hl inner join sal as s on hl.unitid eq s.unitid

	;

quit;
 
proc means data=mergedSalaries n nmiss;

run;
 
proc stdize data=mergedSalaries out=mergedSalariesCentered method=mean;

	var tuition1k;

run;
 
/**additive model**/

ods graphics off;

proc glm data=mergedSalariesCentered;

	class hloffersub;

	model GradRate = hloffersub tuition1k AvgSalary / solution;

	lsmeans hloffersub / lines adjust=tukey;

run;
 
proc means data=mergedSalariesCentered min q1 median mean q3 max;

	class hloffersub;

	var tuition1k AvgSalary;

	ways 0 1;

run;
 
/**Cross product**/

ods graphics off;

proc glm data=mergedSalariesCentered;

	class hloffersub;

	model GradRate = hloffersub|tuition1k hloffersub|AvgSalary / solution;

	lsmeans hloffersub / at (tuition1k AvgSalary)=(-14 0) lines adjust=tukey;

	lsmeans hloffersub / at (tuition1k AvgSalary)=(-5 2000000) lines adjust=tukey;

	lsmeans hloffersub / at (tuition1k AvgSalary)=(11 8100000) lines adjust=tukey;

	*ods select lsmlines;

run;
 
ods graphics off;

proc glm data=mergedSalariesCentered;

	class hloffersub;

	model GradRate = hloffersub|tuition1k hloffersub|AvgSalary tuition1k*AvgSalary / solution;

	lsmeans hloffersub / at (tuition1k AvgSalary)=(-14 0) lines adjust=tukey;

	lsmeans hloffersub / at (tuition1k AvgSalary)=(-5 2000000) lines adjust=tukey;

	lsmeans hloffersub / at (tuition1k AvgSalary)=(11 8100000) lines adjust=tukey;

run;
 
 
proc freq data=ipeds.salaries;

	tables rank;

run;
 
proc contents data=ipeds.salaries;

run;

 