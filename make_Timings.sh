#!/bin/bash


#Check whether the file subjList.txt exists; if not, create it
if [ ! -f subjList.txt ]; then
	ls | grep ^sub- > subjList.txt
fi

#Loop over all subjects and format timing files into FSL format
for subj in `cat subjList.txt`; do
	cd $subj/ses-01/func
	for run in `seq -f '%02g' 1 5`; do 
	cat ${subj}_ses-01_task-Catgs_run-${run}_events.tsv | awk '{if ($3=="ANIMAL_BIRD") {print $1, $2, 1}}' > ANIMAL_BIRD-run${run}.txt
	# awk '{if ($3 ~ /^ANIMAL_BIRD/) {print $1, $2, 1}}' > ANIMAL_BIRD-run${run}.txt
	cat ${subj}_ses-01_task-Catgs_run-${run}_events.tsv | awk '{if ($3=="ANIMAL_OTHER") {print $1, $2, 1}}' > ANIMAL_OTHER-run${run}.txt
	
	cat ${subj}_ses-01_task-Catgs_run-${run}_events.tsv | awk '{if ($3=="HUMAN_NONVOC") {print $1, $2, 1}}' > HUMAN_NONVOC-run${run}.txt
	cat ${subj}_ses-01_task-Catgs_run-${run}_events.tsv | awk '{if ($3=="HUMAN_VOC") {print $1, $2, 1}}' > HUMAN_VOC-run${run}.txt
	
	cat ${subj}_ses-01_task-Catgs_run-${run}_events.tsv | awk '{if ($3=="MANIP_ACTWITH") {print $1, $2, 1}}' > MANIP_TOOL-run${run}.txt
	cat ${subj}_ses-01_task-Catgs_run-${run}_events.tsv | awk '{if ($3=="MANIP_GRASPON") {print $1, $2, 1}}' > MANIP_GRASPON-run${run}.txt
	
	cat ${subj}_ses-01_task-Catgs_run-${run}_events.tsv | awk '{if ($3=="BIG_ENV") {print $1, $2, 1}}' > BIG_ENV-run${run}.txt
	cat ${subj}_ses-01_task-Catgs_run-${run}_events.tsv | awk '{if ($3=="BIG_MEC") {print $1, $2, 1}}' > BIG_MEC-run${run}.txt
	
	cat ${subj}_ses-01_task-Catgs_run-${run}_events.tsv | awk '{if ($3=="Target") {print $1, $2, 1}}' > Target-run${run}.txt
	
	done
#Now convert to AFNI format
	timing_tool.py -fsl_timing_files ANIMAL_BIRD*.txt -write_timing ANIMAL_BIRD.1D
	timing_tool.py -fsl_timing_files ANIMAL_OTHER*.txt -write_timing ANIMAL_OTHER.1D
	
	timing_tool.py -fsl_timing_files HUMAN_NONVOC*.txt -write_timing HUMAN_NONVOC.1D
	timing_tool.py -fsl_timing_files HUMAN_VOC*.txt -write_timing HUMAN_VOC.1D	
	
	timing_tool.py -fsl_timing_files MANIP_TOOL*.txt -write_timing MANIP_TOOL.1D
	timing_tool.py -fsl_timing_files MANIP_GRASPON*.txt -write_timing MANIP_GRASPON.1D
	
	timing_tool.py -fsl_timing_files BIG_ENV*.txt -write_timing BIG_ENV.1D
	timing_tool.py -fsl_timing_files BIG_MEC*.txt -write_timing BIG_MEC.1D
	
	timing_tool.py -fsl_timing_files Target*.txt -write_timing Target.1D

	mkdir -p ../../../stimuli_time/$subj && mv *run*.txt ../../../stimuli_time/$subj
	mv *.1D ../../../stimuli_time/$subj
	
	cd ../../..

done
