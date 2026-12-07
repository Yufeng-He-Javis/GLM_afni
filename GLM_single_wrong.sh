#!/bin/bash
session="ses-01"
taskname="Catgs"
# if [ "$#" -gt 0 ]; then
#     i="$1"  # 将第一个参数设置为变量 i
# else
	
for i in `cat $HOME/VAT_predict/GLM_afni/subjList.txt`; do

  subj_input_dir=$HOME/VAT_predict/Prepocessing/output/derivate/fmriprep/$i/ses-01/func
  output_dir=$HOME/VAT_predict/GLM_DWI_space/output
  subj_output_dir=${output_dir}/${i} #定义输出文件夹
  if [ ! -d ${subj_output_dir} ]; then
    mkdir -p ${subj_output_dir}
  fi
# transform to DWI space,using transform matrix in tract_fsl,and Processing T1 space data.  
#   matrxi_path=/Users/yufenghe/VAT_predict/tract_fsl/track_output/${i}
#   cd ${subj_input_dir}
#   
#   for run in 01 02 03 04 05; do  #each run scale
#     func_T1=${i}_${session}_task-${taskname}_run-${run}_space-T1w_desc-preproc_bold.nii.gz
# 	mask_T1=${i}_${session}_task-${taskname}_run-${run}_space-T1w_desc-brain_mask.nii.gz
# 	mri_vol2vol --mov ${matrxi_path}/first_b0_preproced.nii.gz \
# 	--targ ${func_T1} \
# 	--reg ${matrxi_path}/register.lta \
# 	--inv --no-save-reg \
# 	--interp trilin \
# 	--o ${subj_output_dir}/${i}_run-${run}_space-DWI_desc-preproc_bold.nii.gz
# 	mri_vol2vol --mov ${matrxi_path}/first_b0_preproced.nii.gz \
# 	--targ ${mask_T1} \
# 	--reg ${matrxi_path}/register.lta \
# 	--inv --no-save-reg \
# 	--interp trilin \
# 	--o ${subj_output_dir}/${i}_run-${run}_space-DWI_desc-brain_mask.nii.gz	
#   done
  for run in 01 02 03 04 05; do        #循环做平滑处理
    3dmerge -1blur_fwhm 4.0 -doall -prefix r${run}_blur.nii \
        ${i}_task-flanker_run-${run}_space-MNI152NLin2009cAsym_res-2_desc-preproc_bold.nii.gz;
	done
  cd ${subj_output_dir}
  for run in 01 02 03 04 05; do  #each run scale
    3dTstat -mean -prefix rm.mean_r${run}.nii ${i}_run-${run}_space-DWI_desc-preproc_bold.nii.gz # AFNI 工具 3dTstat 计算输入文件的时间维度平均值。
    3dcalc -a ${i}_run-${run}_space-DWI_desc-preproc_bold.nii.gz -b rm.mean_r${run}.nii \
      -c ${i}_run-${run}_space-DWI_desc-brain_mask.nii.gz \
      -expr 'c * min(200, a/b*100)*step(a)*step(b)' \
      -prefix ${subj_output_dir}/r${run}_scale.nii;
  done
  rm rm*;
  3dmask_tool -inputs *space-DWi*mask.nii.gz -union -prefix ${subj_output_dir}/full_mask.nii
  ## 根据afni的要求定义头动文件，后边的run需要在前面补上0
  for reg in trans_x trans_y trans_z rot_x rot_y rot_z; do
    for run in 01 02 03 04 05; do
     awk -v col=$reg 'NR==1{for(i=1;i<=NF;i++){if($i==col){c=i;break}} print $i} NR>1{print $c}' *run-${run}_desc-confounds_timeseries.tsv > ${reg}_run${run}_all_tmp.txt;
     sed '1d' ${reg}_run${run}_all_tmp.txt > ${reg}_run${run}_noHead_tmp.txt
     sed '1!d' ${reg}_run${run}_all_tmp.txt > ${reg}_run${run}_Head_tmp.txt
    done
  done

  for run in 01 02 03 04 05; do
    NT=`3dinfo -nt ${subj_output_dir}/r${run}_scale.nii`
    if [ -f zeros_tmp.txt ]; then rm zeros${run}_tmp.txt; fi
    for ((j=0; j<$NT; j++)); do echo 0 >> zeros${run}_tmp.txt; done
    for reg in trans_x trans_y trans_z rot_x rot_y rot_z; do
      num_zeros=$((10#$run - 1)) # 计算需要的 zeros_tmp.txt 数量，减去 1
      if [ $num_zeros -eq 0 ]; then
        cat ${reg}_run${run}_noHead_tmp.txt > ${subj_output_dir}/${reg}_run${run}.txt
      else
        cat $(for n in $(seq 1 $num_zeros); do echo -n "zeros0${n}_tmp.txt "; done) ${reg}_run${run}_noHead_tmp.txt > ${subj_output_dir}/${reg}_run${run}.txt
      fi
	done
  done

  rm *tmp*
  cd ${subj_output_dir}
  echo running ${i}
  tcsh ~/VAT_predict/GLM_afni/code/doDecon.sh $i

done