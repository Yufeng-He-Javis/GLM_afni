#!/bin/bash -xef

dirA=derivatives/fmriprep

# specify and possibly create results directory
results_dir=test.results
if [ ! -d $results_dir ]; then mkdir $results_dir; fi

# ------------------------- process the data -------------------------

3dttest++ -prefix $results_dir/Flanker-Inc-Con                     \
          -setA Inc-Con                                            \
             01 "$dirA/sub-01/func/stats.sub-01+tlrc[7]" \
             02 "$dirA/sub-02/func/stats.sub-02+tlrc[7]" \
             03 "$dirA/sub-03/func/stats.sub-03+tlrc[7]" \
             04 "$dirA/sub-04/func/stats.sub-04+tlrc[7]" \
             05 "$dirA/sub-05/func/stats.sub-05+tlrc[7]" \
             06 "$dirA/sub-06/func/stats.sub-06+tlrc[7]" \
             07 "$dirA/sub-07/func/stats.sub-07+tlrc[7]" \
             08 "$dirA/sub-08/func/stats.sub-08+tlrc[7]" \
             09 "$dirA/sub-09/func/stats.sub-09+tlrc[7]" \
             10 "$dirA/sub-10/func/stats.sub-10+tlrc[7]" \
             11 "$dirA/sub-11/func/stats.sub-11+tlrc[7]" \
             12 "$dirA/sub-12/func/stats.sub-12+tlrc[7]" \
             13 "$dirA/sub-13/func/stats.sub-13+tlrc[7]" \
             14 "$dirA/sub-14/func/stats.sub-14+tlrc[7]" \
             15 "$dirA/sub-15/func/stats.sub-15+tlrc[7]" \
             16 "$dirA/sub-16/func/stats.sub-16+tlrc[7]" \
             17 "$dirA/sub-17/func/stats.sub-17+tlrc[7]" \
             18 "$dirA/sub-18/func/stats.sub-18+tlrc[7]" \
             19 "$dirA/sub-19/func/stats.sub-19+tlrc[7]" \
             20 "$dirA/sub-20/func/stats.sub-20+tlrc[7]" \
             21 "$dirA/sub-21/func/stats.sub-21+tlrc[7]" \
             22 "$dirA/sub-22/func/stats.sub-22+tlrc[7]" \
             23 "$dirA/sub-23/func/stats.sub-23+tlrc[7]" \
             24 "$dirA/sub-24/func/stats.sub-24+tlrc[7]" \
             25 "$dirA/sub-25/func/stats.sub-25+tlrc[7]" \
             26 "$dirA/sub-26/func/stats.sub-26+tlrc[7]"