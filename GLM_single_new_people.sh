#!/bin/bash
session="ses-01"
taskname="Catgs"
	
for i in `cat $HOME/VAT_predict/subjList_NEW.txt`; do
#i=$1
  subj_input_dir=/Users/yufenghe/VAT_predict/fmriprep_new/$i/ses-01/func
  output_dir=$HOME/VAT_predict/GLM_DWI_space/output_rerun
  subj_output_dir=${output_dir}/${i} #定义输出文件夹
  if [ ! -d ${subj_output_dir} ]; then
    mkdir -p ${subj_output_dir}
  fi
  cd ${subj_input_dir}
#   for run in 01 02 03 04 05; do        #循环做平滑处理
#     func_in_T1=${i}_${session}_task-${taskname}_run-${run}_space-T1w_desc-preproc_bold.nii.gz
#     3dTcat ${func_in_T1}[4-$] -output ${subj_output_dir}/r${run}_remove_four.nii
#     3dmerge -1blur_fwhm 4.0 -doall -prefix ${subj_output_dir}/r${run}_blur_T1.nii ${subj_output_dir}/r${run}_remove_four.nii
#   done
  for run in 01 02 03 04 05; do  #each run scale
    func_in_T1=${i}_${session}_task-${taskname}_run-${run}_space-T1w_desc-preproc_bold.nii.gz
    3dTstat -mean -prefix rm.mean_r${run}.nii ${subj_input_dir}/${func_in_T1}; # AFNI 工具 3dTstat 计算输入文件的时间维度平均值。
    3dcalc -a ${subj_input_dir}/${func_in_T1} -b rm.mean_r${run}.nii \
      -c ${i}_${session}_task-${taskname}_run-${run}_space-T1w_desc-brain_mask.nii.gz        \
      -expr 'c * min(200, a/b*100)*step(a)*step(b)'       \
      -prefix ${subj_output_dir}/r${run}_scale_T1_no_smooth.nii;
  done
  rm rm*;
  3dmask_tool -inputs *space-T1w*mask.nii.gz -union -prefix ${subj_output_dir}/full_mask_T1.nii
  ## 根据afni的要求定义头动文件，后边的run需要在前面补上0
  for reg in trans_x trans_y trans_z rot_x rot_y rot_z; do
    for run in 01 02 03 04 05; do
     awk -v col=$reg 'NR==1{for(i=1;i<=NF;i++){if($i==col){c=i;break}} print $i} NR>5{print $c}' *run-${run}_desc-confounds_timeseries.tsv > ${reg}_run${run}_all_tmp.txt;
     sed '1d' ${reg}_run${run}_all_tmp.txt > ${reg}_run${run}_noHead_tmp.txt
     sed '1!d' ${reg}_run${run}_all_tmp.txt > ${reg}_run${run}_Head_tmp.txt
    done
  done

  for run in 01 02 03 04 05; do
    NT=`3dinfo -nt ${subj_output_dir}/r${run}_scale_T1.nii`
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
  tcsh ~/VAT_predict/GLM_T1/code/doDecon.sh $i

done