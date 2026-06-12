/* ------------------------------------------------------------------ */
/* Derived from "GLM 1 Homework.sas" (Question 1).                      */
/* PROC SQL: derive the graduation rate as Completers/Incoming via a    */
/* self-join on the Graduation table, then build the analysis frame by  */
/* joining institutional characteristics, tuition, and the grad rate.   */
/* Original libname IPEDS data is supplied here as sample WORK tables    */
/* (see autoexec.sas) with the same column names/types.                 */
/* ------------------------------------------------------------------ */

/*QUESTION 1**/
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

proc print data=MetroMerged;
run;
