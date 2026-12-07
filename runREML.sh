for i in `cat $HOME/VAT_predict/GLM_afni/subjList.txt`; do
	
	output_dir=$HOME/VAT_predict/GLM_afni/output
  	subj_output_dir=${output_dir}/${i} 
 	cd ${subj_output_dir}
 	tcsh -x stats.REML_cmd
done