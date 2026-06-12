/* ------------------------------------------------------------------ */
/* Derived from "GLM 1 Homework.sas" (Question 2).                      */
/* Recode the IPEDS locale code into City/Suburb/Town/Rural with a      */
/* CASE expression, mean-center tuition, then fit the additive ANCOVA   */
/* model GradRate = loc tuition1k with PROC GLM and compare locale       */
/* least-squares means (Tukey-adjusted).                                */
/* Mock IPEDS tables are supplied in autoexec.sas.                      */
/* ------------------------------------------------------------------ */

proc sql;
	create table GradRates as
		select Grads.UnitID, Grads.Total/Cohort.Total as GradRate
		from Graduation(where=(group contains 'Completers')) as Grads
				inner join
		 	Graduation(where=(group contains 'Incoming')) as Cohort
		  on Grads.UnitID eq Cohort.UnitID
	;
quit;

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
		from characteristics as ch inner join tuitionandcosts as t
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
