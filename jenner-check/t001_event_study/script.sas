/* Event Study: Standardized Cumulative Average Abnormal Returns
   Adapted from Event Study_Mean_2.sas
   Uses inline mock data in place of external file library.
   The %scaar macro logic is unchanged from the original. */

%macro scaar;

  data firm; set f;
  time=_n_-52-1;

  proc means data=firm; where time<-2;
  var RET;
  output out=o mean=m std=sd;

  data event; set firm;
  if _n_=1 then set o;

  if time>=-2;
  abnormal=RET-m;

  proc means;
  var abnormal;
  output out=ab
  mean=CAAR
  stderr=STDERROR n=n;

  data save; merge o ab;
  EST_STDERROR=sd/sqrt(n);
  SCAAR=CAAR/STDERROR;
  SCAAR_EST=CAAR/(EST_STDERROR);
  proc print; var m CAAR EST_STDERROR STDERROR SCAAR SCAAR_EST;

%mend;

/* Mock data: two events with 60-week return series */
data f;
  input RET @@;
  datalines;
0.012 -0.003 0.008 0.015 -0.007 0.002 0.011 -0.005 0.009 0.013
-0.004 0.006 0.018 -0.002 0.007 0.014 -0.006 0.003 0.010 -0.001
0.009 0.012 -0.008 0.005 0.016 -0.003 0.008 0.011 -0.007 0.004
0.013 -0.002 0.006 0.017 -0.005 0.009 0.012 -0.004 0.007 0.015
-0.003 0.008 0.011 -0.006 0.004 0.013 -0.001 0.009 0.010 -0.008
0.035 0.042 0.028 0.039 0.031 0.044 0.027 0.036 0.040 0.029
;
%scaar
data all; set save;

data f;
  input RET @@;
  datalines;
0.010 -0.004 0.007 0.013 -0.006 0.001 0.009 -0.003 0.008 0.012
-0.005 0.005 0.017 -0.003 0.006 0.013 -0.007 0.002 0.009 -0.002
0.008 0.011 -0.009 0.004 0.015 -0.004 0.007 0.010 -0.008 0.003
0.012 -0.003 0.005 0.016 -0.006 0.008 0.011 -0.005 0.006 0.014
-0.004 0.007 0.010 -0.007 0.003 0.012 -0.002 0.008 0.009 -0.009
0.030 0.038 0.025 0.035 0.028 0.041 0.023 0.032 0.037 0.026
;
%scaar
data all; set all save;

proc means data=all;
var SCAAR SCAAR_EST;
output out=ttest
t=ttest_Event ttest_Est;

proc print; var ttest_Event ttest_Est;
proc print data=all;
