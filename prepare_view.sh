for subjID in `cat $HOME/VAT_predict/GLM_DWI_space/subjList.txt`; do
	Input_subj_dir=/Users/yufenghe/VAT_predict/GLM_DWI_space/output_rerun/${subjID}
 	freesufur_dir=$SUBJECTS_DIR/${subjID}
# 	3dTcat "${Input_subj_dir}/stats.${subjID}+orig.BRIK.gz[29]" -output ${Input_subj_dir}/${subjID}_human_big_T_stat.nii.gz
# 	3dTcat "${Input_subj_dir}/stats.${subjID}+orig.BRIK.gz[32]" -output ${Input_subj_dir}/${subjID}_big_human_T_stat.nii.gz
# 	3dTcat "${Input_subj_dir}/stats.${subjID}+orig.BRIK.gz[35]" -output ${Input_subj_dir}/${subjID}_human_animal_T_stat.nii.gz
# 	3dTcat "${Input_subj_dir}/stats.${subjID}+orig.BRIK.gz[38]" -output ${Input_subj_dir}/${subjID}_human_grasp_T_stat.nii.gz
# 	3dTcat "${Input_subj_dir}/stats.${subjID}+orig.BRIK.gz[41]" -output ${Input_subj_dir}/${subjID}_big_animal_T_stat.nii.gz
# 	3dTcat "${Input_subj_dir}/stats.${subjID}+orig.BRIK.gz[44]" -output ${Input_subj_dir}/${subjID}_big_grasp_T_stat.nii.gz
# 	cp ${freesufur_dir}/mri/aparc+aseg.mgz ${Input_subj_dir}
# 	cp ${freesufur_dir}/mri/orig.mgz ${Input_subj_dir}
	cp ${freesufur_dir}/surf/lh.pial ${Input_subj_dir}
	cp ${freesufur_dir}/surf/rh.pial ${Input_subj_dir}
# cp -r ${freesufur_dir}/label ${Input_subj_dir}
# 	T1_name=${subjID}_ses-01_space-MNI152NLin2009cAsym_desc-preproc_T1w.nii.gz 
# 	T1_path=/Users/yufenghe/VAT_predict/Prepocessing/output/derivate/fmriprep/${subjID}/ses-01/anat
# 	cp ${T1_path}/${T1_name} ${Input_subj_dir}/T1_MNI.nii.gz
done
# on volume
freeview -v $SUBJECTS_DIR/fbirn-anat-101.v6/mri/orig.mgz \
    $SUBJECTS_DIR/fbirn-anat-101.v6/mri/aparc+aseg.mgz:colormap=lut:opacity=0.2 \
    sig.nii:reg=register.lta:colormap=heat:heatscale=2,2,4 -colorscale \
    -viewport coronal
# on sufur    
    mri_vol2surf --mov sig.nii \
    --reg register.lta \
    --projfrac 0.5 --interp nearest \
    --hemi lh --o lh.sig.mgh
freeview -f $SUBJECTS_DIR/fbirn-anat-101.v6/surf/lh.inflated:annot=aparc.annot:annot_outline=1:overlay=lh.sig.mgh:overlay_threshold=2,5 \
    -viewport 3d
 bbregister --mov ${track_output_path}/first_b0_preproced.nii.gz --T2 \
--s ${subjID} \
--init-fsl --lta ${track_output_path}/register.lta
#### fv -f rh.inflated:annot=label/rh.aparc.annot