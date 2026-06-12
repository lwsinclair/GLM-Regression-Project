/* ------------------------------------------------------------------ */
/* Derived from "GLM 1 Homework.sas" (Question 1).                      */
/* After building the metro-area analysis frame, tabulate the           */
/* core-based statistical area type with PROC FREQ to check the class   */
/* distribution before fitting the GLM.                                 */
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

proc freq data=MetroMerged;
	table cbsatype;
run;
