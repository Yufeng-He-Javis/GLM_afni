tract_path=/Users/yufenghe/VAT_predict/tract_fsl
for subjID in `cat $HOME/VAT_predict/subjList_expect_sub_SCv04.txt`; do

#生成t-map	

	Tmap_subj_dir="$HOME/VAT_predict/GLM_DWI_space/t_map_in_DWI/${subjID}"
	mkdir -p ${Tmap_subj_dir}
	Input_subj_dir=$HOME/VAT_predict/GLM_DWI_space/output_rerun/${subjID}
	
	3dTcat "${Input_subj_dir}/stats.${subjID}+orig.BRIK.gz[29]" -output ${Tmap_subj_dir}/${subjID}_human_big_T_stat.nii.gz
	3dTcat "${Input_subj_dir}/stats.${subjID}+orig.BRIK.gz[32]" -output ${Tmap_subj_dir}/${subjID}_big_human_T_stat.nii.gz
	3dTcat "${Input_subj_dir}/stats.${subjID}+orig.BRIK.gz[35]" -output ${Tmap_subj_dir}/${subjID}_human_animal_T_stat.nii.gz
	3dTcat "${Input_subj_dir}/stats.${subjID}+orig.BRIK.gz[38]" -output ${Tmap_subj_dir}/${subjID}_human_grasp_T_stat.nii.gz
	3dTcat "${Input_subj_dir}/stats.${subjID}+orig.BRIK.gz[41]" -output ${Tmap_subj_dir}/${subjID}_big_animal_T_stat.nii.gz
	3dTcat "${Input_subj_dir}/stats.${subjID}+orig.BRIK.gz[44]" -output ${Tmap_subj_dir}/${subjID}_big_grasp_T_stat.nii.gz

#准备注册到dwi中

	matrxi_path=${tract_path}/track_output/${subjID}
	cd ${Tmap_subj_dir}
	
	for T_stat_name in ${Tmap_subj_dir}/${subjID}_*_T_stat.nii.gz; do
    	output_name="DWI_$(basename ${T_stat_name})"

		mri_vol2vol --mov ${matrxi_path}/first_b0_preproced.nii.gz \
			--targ "${T_stat_name}" \
			--lta ${matrxi_path}/register.lta \
			--inv --no-save-reg \
			--interp trilin \
			--o ${Tmap_subj_dir}/${output_name}
	done
	
#抽取tmap_in_dwi中seedmask内的值
	mask_path=${matrxi_path}/seed_ctx-rh-fusiform.nii.gz #need to deit
	seed_name=R_FFA
	extract_t_map_path=/Users/yufenghe/VAT_predict/GLM_DWI_space/extract_t_map/${seed_name}
	mkdir -p ${extract_t_map_path}
	for T_stat_name in ${Tmap_subj_dir}/DWI_${subjID}_*_T_stat.nii.gz; do
		base_name="$(basename "${T_stat_name}" .nii.gz)"  
		file_name="${extract_t_map_path}/${base_name}_aparc_${seed_name}.tsv"
		rm -f "${file_name}"
		3dmaskdump -noijk -mask ${mask_path} ${T_stat_name} > ${file_name}
	done
	3dmaskdump -mask ${mask_path} ${T_stat_name} | awk '{print $1, $2, $3}' > ${extract_t_map_path}/${subjID}_IJK_aparc_${seed_name}.tsv
done
# for subjID in `cat $HOME/VAT_predict/GLM_DWI_space/subjList.txt`; do
# matrxi_path=$HOME/VAT_predict/tract_fsl/track_output/${subjID}
# Tmap_subj_dir="$HOME/VAT_predict/GLM_DWI_space/t_map/${subjID}"
# cp ${matrxi_path}/first_b0_preproced.nii.gz ${Tmap_subj_dir}/${subjID}_first_b0_preproced.nii.gz
# done