/* ------------------------------------------------------------------ */
/* Mock IPEDS-shaped sample data (stands in for the external IPEDS      */
/* libname the original homework reads from ~/IPEDS).                   */
/* Column names/types match what the homework's PROC SQL expects:       */
/*   Graduation:      UnitID, Total, group                              */
/*   characteristics: UnitID, cbsatype, locale, hloffer                 */
/*   tuitionandcosts: UnitID, tuition2                                  */
/*   salaries:        unitid, rank, sa09mot, sa09mct                    */
/* 20 synthetic institutions. obs capped at 100.                        */
/* ------------------------------------------------------------------ */
options obs=100;

data Graduation;
  length group $40;
  input UnitID group $ Total;
  datalines;
1001 Completers 420
1001 Incoming 1200
1002 Completers 880
1002 Incoming 1500
1003 Completers 310
1003 Incoming 1500
1004 Completers 1500
1004 Incoming 2000
1005 Completers 250
1005 Incoming 1100
1006 Completers 700
1006 Incoming 1400
1007 Completers 960
1007 Incoming 1600
1008 Completers 540
1008 Incoming 1300
1009 Completers 1180
1009 Incoming 1700
1010 Completers 330
1010 Incoming 1250
1011 Completers 800
1011 Incoming 1450
1012 Completers 610
1012 Incoming 1350
1013 Completers 1320
1013 Incoming 1800
1014 Completers 470
1014 Incoming 1280
1015 Completers 720
1015 Incoming 1400
1016 Completers 1010
1016 Incoming 1550
1017 Completers 390
1017 Incoming 1220
1018 Completers 860
1018 Incoming 1480
1019 Completers 580
1019 Incoming 1320
1020 Completers 1240
1020 Incoming 1750
;
run;

data characteristics;
  input UnitID cbsatype locale hloffer;
  datalines;
1001 1 11 9
1002 1 12 9
1003 2 21 7
1004 1 11 9
1005 2 31 5
1006 1 13 8
1007 2 22 9
1008 -2 41 4
1009 1 11 9
1010 2 32 6
1011 1 12 7
1012 2 23 9
1013 1 11 9
1014 -2 42 3
1015 2 21 8
1016 1 13 9
1017 2 33 5
1018 1 12 9
1019 2 21 7
1020 1 11 9
;
run;

data tuitionandcosts;
  input UnitID tuition2;
  datalines;
1001 38500
1002 41200
1003 22300
1004 52800
1005 14900
1006 33100
1007 45600
1008 9800
1009 49200
1010 18700
1011 27400
1012 39900
1013 55300
1014 8200
1015 31600
1016 47800
1017 16200
1018 42700
1019 24800
1020 51100
;
run;

data salaries;
  input unitid rank sa09mot sa09mct;
  datalines;
1001 7 92000 88000
1002 7 98000 94000
1003 7 71000 68000
1004 7 115000 110000
1005 7 58000 55000
1006 7 84000 80000
1007 7 101000 97000
1008 7 49000 47000
1009 7 108000 103000
1010 7 63000 60000
1011 7 77000 74000
1012 7 95000 91000
1013 7 121000 116000
1014 7 45000 43000
1015 7 82000 79000
1016 7 104000 99000
1017 7 60000 57000
1018 7 99000 95000
1019 7 73000 70000
1020 7 113000 108000
;
run;
