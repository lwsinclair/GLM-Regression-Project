/* ------------------------------------------------------------------ */
/* Derived from "GLM 1 Homework.sas" (Question 1, cross-product model). */
/* Fit the interaction (cross-product) ANCOVA model                     */
/* GradRate = cbsatype | tuition1k with PROC GLM, which expands to the   */
/* main effects plus the cbsatype*tuition1k interaction, testing whether */
/* the tuition slope differs across metro-area types.                   */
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

proc stdize data=MetroMerged out=MetroMergedCentered method=mean;
	var tuition1k;
run;

/**Cross product**/
ods graphics off;
proc glm data=MetroMergedCentered;
	class cbsatype;
	model GradRate = cbsatype|tuition1k / solution;
run;
