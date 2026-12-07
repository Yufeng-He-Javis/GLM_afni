tract_path=/Users/yufenghe/VAT_predict/tract_fsl
mkdir -p /Users/yufenghe/VAT_predict/predict/input/R-PPA_t_map_aparc
for subjID in `cat $HOME/VAT_predict/GLM_DWI_space/subjList.txt`; do

Tmap_subj_dir="$HOME/VAT_predict/GLM_DWI_space/t_map/${subjID}"
mkdir -p ${Tmap_subj_dir}

matrxi_path=$HOME/VAT_predict/tract_fsl/track_output/${subjID}
mask_path=${matrxi_path}/seed_ctx-rh-parahippocampal_mask.nii.gz
cd ${Tmap_subj_dir}

T_stat_name=DWI_${subjID}_big_grasp_T_stat.nii.gz ######need to edit 
seed_name=PPC

base_name="${T_stat_name%.nii.gz}" 
file_name="${Tmap_subj_dir}/${base_name}_aparc_${seed_name}.tsv"
rm -f "${Tmap_subj_dir}/${base_name}_aparc.tsv"
3dmaskdump -noijk -mask ${mask_path} ${Tmap_subj_dir}/${T_stat_name} > ${file_name}

3dmaskdump -mask ${mask_path} ${Tmap_subj_dir}/${T_stat_name} | awk '{print $1, $2, $3}' > ${Tmap_subj_dir}/IJK_aparc_${seed_name}.tsv
cp ${file_name} /Users/yufenghe/VAT_predict/predict/input/R-PPA_t_map_aparc/

done
