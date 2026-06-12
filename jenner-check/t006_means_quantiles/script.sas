/* ------------------------------------------------------------------ */
/* Derived from "GLM 1 Homework.sas" (Question 3).                      */
/* Recode the highest-offering code into degree tiers, then summarize    */
/* centered tuition by tier with PROC MEANS using a five-number          */
/* summary (min, Q1, median, Q3, max) and WAYS 0 1 to report both the    */
/* overall row and the per-tier rows.                                    */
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
		from characteristics as ch inner join tuitionandcosts as t
					on ch.UnitID eq  t.UnitID
			inner join GradRates as gr on t.unitId eq gr.unitID
	;
quit;

proc stdize data=hlMerged out=hlMergedCentered method=mean;
	var tuition1k;
run;

proc means data=hlMergedCentered min q1 median q3 max;
	class hloffersub;
	var tuition1k;
	ways 0 1;
run;
