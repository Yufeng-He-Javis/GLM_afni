#!/bin/tcsh
# For the fMRIPrep tutorial, copy and paste this into the "func" directory of ${subj} in the "derivatives/fmriprep" folder
# and type: "tcsh doDecon.sh ${subj}"

# Check for subject argument
if ( $#argv > 0 ) then
    set subj = $argv[1]
else
    set subj = s01
endif
# foreach subj (cat '$HOME/VAT_predict/GLM_afni/subjList.txt')
set dir = "$HOME/VAT_predict/GLM_T1/output/$subj"
# Set TR based on subject type
if ( "$subj" =~ "*EB*" || "$subj" =~ "*SCa*" ) then
    set TR = 4
    set plort = 4
else if ( "$subj" =~ "*SCv*" ) then
    set TR = 2
    set plort = 3
endif

# Initialize variables
set num_stimts = 39
set move_labels = ('trans_x' 'trans_y' 'trans_z' 'rot_x' 'rot_y' 'rot_z')

# Initialize cmd variable r${run}_scale_T1_no_smooth.nii
set cmd = "3dDeconvolve -input r*_scale_T1_no_smooth.nii -mask full_mask_T1_no_smooth.nii -polort $plort -num_stimts $num_stimts -stim_times_subtract 0.967"
set cmd = "$cmd -stim_times 1 ../stimuli_time/${subj}/ANIMAL_BIRD.1D 'BLOCK($TR,1)' -stim_label 1 ANIMAL_BIRD"
set cmd = "$cmd -stim_times 2 ../stimuli_time/${subj}/ANIMAL_OTHER.1D 'BLOCK($TR,1)' -stim_label 2 ANIMAL_OTHER"
set cmd = "$cmd -stim_times 3 ../stimuli_time/${subj}/BIG_ENV.1D 'BLOCK($TR,1)' -stim_label 3 BIG_ENV"
set cmd = "$cmd -stim_times 4 ../stimuli_time/${subj}/BIG_MEC.1D 'BLOCK($TR,1)' -stim_label 4 BIG_MEC"
set cmd = "$cmd -stim_times 5 ../stimuli_time/${subj}/HUMAN_NONVOC.1D 'BLOCK($TR,1)' -stim_label 5 HUMAN_NONVOC"
set cmd = "$cmd -stim_times 6 ../stimuli_time/${subj}/HUMAN_VOC.1D 'BLOCK($TR,1)' -stim_label 6 HUMAN_VOC"
set cmd = "$cmd -stim_times 7 ../stimuli_time/${subj}/MANIP_GRASPON.1D 'BLOCK($TR,1)' -stim_label 7 MANIP_GRASPON"
set cmd = "$cmd -stim_times 8 ../stimuli_time/${subj}/MANIP_TOOL.1D 'BLOCK($TR,1)' -stim_label 8 MANIP_TOOL"
set cmd = "$cmd -stim_times 9 ../stimuli_time/${subj}/Target.1D 'BLOCK($TR,1)' -stim_label 9 Target"

# Loop through runs (01, 02, 03, 04, 05)
@ k = 10
foreach run (01 02 03 04 05)
    # Start motion regressors at index 10
    
    foreach move_label ($move_labels)
        set move_file = "${move_label}_run${run}.txt"
        set cmd = "$cmd -stim_file $k ${move_file}'[0]' -stim_base $k -stim_label $k ${move_label}_${run}"
        @ k++
    end
end

# add gltsym
set cmd = "$cmd -jobs 8"
set cmd = "$cmd -num_glt 21"
set cmd = "$cmd -gltsym 'SYM: HUMAN_VOC +HUMAN_NONVOC -BIG_MEC -BIG_ENV' -glt_label 1 human-big"
set cmd = "$cmd -gltsym 'SYM: BIG_MEC +BIG_ENV -HUMAN_VOC -HUMAN_NONVOC' -glt_label 2 big-human"
set cmd = "$cmd -gltsym 'SYM: HUMAN_VOC +HUMAN_NONVOC -ANIMAL_BIRD -ANIMAL_OTHER' -glt_label 3 human-animal"
set cmd = "$cmd -gltsym 'SYM: HUMAN_VOC +HUMAN_NONVOC -MANIP_GRASPON -MANIP_TOOL' -glt_label 4 human-grasp"
set cmd = "$cmd -gltsym 'SYM: BIG_MEC +BIG_ENV -ANIMAL_BIRD -ANIMAL_OTHER' -glt_label 5 big-animal"
set cmd = "$cmd -gltsym 'SYM: BIG_MEC +BIG_ENV -MANIP_GRASPON -MANIP_TOOL' -glt_label 6 big-grasp"
set cmd = "$cmd -gltsym 'SYM: HUMAN_VOC -BIG_ENV' -glt_label 7 human_voc-big_ENV"
set cmd = "$cmd -gltsym 'SYM: BIG_ENV -HUMAN_VOC' -glt_label 8 big_ENV-human_voc"
set cmd = "$cmd -gltsym 'SYM: HUMAN_NONVOC -BIG_MEC' -glt_label 9 human_novoc-big_MEC"
set cmd = "$cmd -gltsym 'SYM: BIG_MEC -HUMAN_NONVOC' -glt_label 10 big_MEC-human_novoc"
set cmd = "$cmd -gltsym 'SYM: HUMAN_VOC -MANIP_GRASPON' -glt_label 11 human_voc-MANIP_grasp"
set cmd = "$cmd -gltsym 'SYM: BIG_ENV -MANIP_GRASPON' -glt_label 12 big_ENV-MANIP_grasp"
set cmd = "$cmd -gltsym 'SYM: HUMAN_VOC -MANIP_TOOL' -glt_label 13 human_voc-MANIP_Tool"
set cmd = "$cmd -gltsym 'SYM: BIG_ENV -MANIP_TOOL' -glt_label 14 big_ENV-MANIP_Tool"
set cmd = "$cmd -gltsym 'SYM: HUMAN_VOC -HUMAN_NONVOC' -glt_label 15 human_voc-human_novoc"
set cmd = "$cmd -gltsym 'SYM: BIG_ENV -BIG_MEC' -glt_label 16 big_ENV-big_MEC"
set cmd = "$cmd -gltsym 'SYM: MANIP_GRASPON -MANIP_TOOL' -glt_label 17 MANIP_grasp-MANIP_Tool"
set cmd = "$cmd -gltsym 'SYM: 3*BIG_ENV +3*BIG_MEC -HUMAN_VOC -HUMAN_NONVOC -MANIP_GRASPON -MANIP_TOOL -ANIMAL_BIRD -ANIMAL_OTHER' -glt_label 18 big-all"
set cmd = "$cmd -gltsym 'SYM: 3*HUMAN_VOC +3*HUMAN_NONVOC -BIG_MEC -BIG_ENV -MANIP_GRASPON -MANIP_TOOL -ANIMAL_BIRD -ANIMAL_OTHER' -glt_label 19 human-all"
set cmd = "$cmd -gltsym 'SYM: 3*MANIP_GRASPON +3*MANIP_TOOL -BIG_MEC -BIG_ENV -HUMAN_NONVOC -HUMAN_VOC -ANIMAL_BIRD -ANIMAL_OTHER' -glt_label 20 grasp-all"
set cmd = "$cmd -gltsym 'SYM: 3*ANIMAL_BIRD +3*ANIMAL_OTHER -BIG_MEC -BIG_ENV -MANIP_GRASPON -MANIP_TOOL -HUMAN_VOC -HUMAN_NONVOC' -glt_label 21 animal-all"
set cmd = "$cmd -fout -tout -x1D X_no_smooth.xmat.1D -xjpeg X_no_smooth.jpg -x1D_uncensored X_no_smooth.nocensor.xmat.1D -fitts fitts_no_smooth.$subj -errts errts_no_smooth.$subj -bucket stats_no_smooth.$subj"


echo "Running:$subj"
echo "$cmd"
eval "$cmd"
# run  REML 
tcsh -x stats_no_smooth.REML_cmd

# -regress_extra_ortvec (and -regress_extra_ortvec_labels)

# end
# set cmd = '3dDeconvolve -input r*_scale.nii \
#     -mask full_mask.nii \
#     -polort 2 \
#     -num_stimts $num_st imts \
#     -stim_times 1 ../stimuli_time/${subj}/ANIMAL_BIRD.1D '\''BLOCK($TR,1)'\'' \
#     -stim_label 1 ANIMAL_BIRD \
#     -stim_times 2 ../stimuli_time/${subj}/ANIMAL_OTHER.1D '\''BLOCK($TR,1)'\'' \
#     -stim_label 2 ANIMAL_OTHER \
#     -stim_times 3 ../stimuli_time/${subj}/BIG_ENV.1D '\''BLOCK($TR,1)'\'' \
#     -stim_label 3 BIG_ENV \
#     -stim_times 4 ../stimuli_time/${subj}/BIG_MEC.1D '\''BLOCK($TR,1)'\'' \
#     -stim_label 4 BIG_MEC \
#     -stim_times 5 ../stimuli_time/${subj}/HUMAN_NONVOC.1D '\''BLOCK($TR,1)'\'' \
#     -stim_label 5 HUMAN_NONVOC \
#     -stim_times 6 ../stimuli_time/${subj}/HUMAN_VOC.1D '\''BLOCK($TR,1)'\'' \
#     -stim_label 6 HUMAN_VOC \
#     -stim_times 7 ../stimuli_time/${subj}/MANIP_GRASPON.1D '\''BLOCK($TR,1)'\'' \
#     -stim_label 7 MANIP_GRASPON \
#     -stim_times 8 ../stimuli_time/${subj}/MANIP_TOOL.1D '\''BLOCK($TR,1)'\'' \
#     -stim_label 8 MANIP_TOOL \
#     -stim_times 9 ../stimuli_time/${subj}/Target.1D '\''BLOCK($TR,1)'\'' \
#     -stim_label 9 Target'

# 3dDeconvolve -input r*_scale.nii                            \
# #    -censor motion_${subj}_censor.1D                                         \
#     -mask full_mask.nii						     \
#     -polort 2                                                                \
#     -num_stimts 14                                                           \
#     -stim_times 1 stimuli/congruent.1D 'BLOCK(2,1)'                          \
#     -stim_label 1 congruent                                                  \
#     -stim_times 2 stimuli/incongruent.1D 'BLOCK(2,1)'                        \
#     -stim_label 2 incongruent                                                \
#     -stim_file 3 trans_x_run1.txt'[0]' -stim_base 3 -stim_label 3 trans_x_01   \
#     -stim_file 4 trans_y_run1.txt'[0]' -stim_base 4 -stim_label 4 trans_y_01  \
#     -stim_file 5 trans_z_run1.txt'[0]' -stim_base 5 -stim_label 5 trans_z_01    \
#     -stim_file 6 rot_x_run1.txt'[0]' -stim_base 6 -stim_label 6 rot_x_01     \
#     -stim_file 7 rot_y_run1.txt'[0]' -stim_base 7 -stim_label 7 rot_y_01     \
#     -stim_file 8 rot_z_run1.txt'[0]' -stim_base 8 -stim_label 8 rot_z_01     \
#     -stim_file 9 trans_x_run2.txt'[0]' -stim_base 9 -stim_label 9 trans_x_02   \
#     -stim_file 10 trans_y_run2.txt'[0]' -stim_base 10 -stim_label 10 trans_y_02    \
#     -stim_file 11 trans_z_run2.txt'[0]' -stim_base 11 -stim_label 11 trans_z_02 \
#     -stim_file 12 rot_x_run2.txt'[0]' -stim_base 12 -stim_label 12 rot_x_02  \
#     -stim_file 13 rot_y_run2.txt'[0]' -stim_base 13 -stim_label 13 rot_y_02  \
#     -stim_file 14 rot_z_run2.txt'[0]' -stim_base 14 -stim_label 14 rot_z_02  \
#     -jobs 8                                                                  \
#     -gltsym 'SYM: incongruent -congruent'				     \
#     -glt_label 1 incongruent-congruent					     \
#     -gltsym 'SYM: congruent -incongruent'				     \
#     -glt_label 2 congruent-incongruent					     \
#     -fout -tout -x1D X.xmat.1D -xjpeg X.jpg                                  \
#     -x1D_uncensored X.nocensor.xmat.1D                                       \
#     -fitts fitts.$subj                                                       \
#     -errts errts.${subj}                                                     \
#     -bucket stats.$subj
