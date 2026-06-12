/* ------------------------------------------------------------------ */
/* Derived from "GLM 1 Homework.sas" (Question 1).                      */
/* Mean-center the tuition covariate with PROC STDIZE (METHOD=MEAN)     */
/* so the intercept and least-squares means in the GLM are interpreted  */
/* at the average tuition level. PROC MEANS confirms the centered       */
/* tuition has mean ~0.                                                 */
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
	create table MetroMerged as
		select ch.UnitID, GradRate, cbsatype, tuition2/1000 as tuition1k
		from characteristics as ch inner join tuitionandcosts as t
					on ch.UnitID eq  t.UnitID
			inner join GradRates as gr on t.unitId eq gr.unitID
		where cbsatype ne -2
	;
quit;

/**Center data??**/
proc stdize data=MetroMerged out=MetroMergedCentered method=mean;
	var tuition1k;
run;

proc means data=MetroMergedCentered mean min max;
	var tuition1k;
run;
