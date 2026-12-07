
#!/bin/bash

# ==================================================
# 1. Define paths
# ==================================================

Input_dir="/Volumes/T7/GLM_T1/Share_individual_T_and_Beta"
Fmriprep_dir="/Volumes/T7/Trento_fmriprep"
Subject_list="/Volumes/T7/GLM_T1/subjList.txt"

Space="MNI152NLin2009cAsym"

Reference="/Volumes/T7/Trento_fmriprep/mni_icbm152_nlin_asym_09c_nifti/mni_icbm152_nlin_asym_09c/mni_icbm152_t1_tal_nlin_asym_09c.nii"

# ==================================================
# 2. Define categories
# ==================================================

categories=(
    ANIMAL_BIRD
    ANIMAL_OTHER
    BIG_ENV
    BIG_MEC
    HUMAN_NONVOC
    HUMAN_VOC
    MANIP_GRASPON
    MANIP_TOOL
)

# ==================================================
# 3. Loop through subjects
# ==================================================

while read -r subjID || [[ -n "${subjID}" ]]; do

    subjID="${subjID//$'\r'/}"

    [[ -z "${subjID}" || "${subjID}" == \#* ]] && continue

    if [[ "${subjID}" != sub-* ]]; then
        subjID="sub-${subjID}"
    fi

    echo "=========================================="
    echo "Processing ${subjID}"
    echo "=========================================="

    # Functional maps directory
    Func_dir="${Input_dir}/func/${subjID}"

    # fMRIPrep anatomical directory
    Anat_dir="${Fmriprep_dir}/${subjID}/ses-01/anat"

    # T1w-to-MNI transformation
    Transform="${Anat_dir}/${subjID}_ses-01_from-T1w_to-${Space}_mode-image_xfm.h5"

    # Check subject functional directory
    if [[ ! -d "${Func_dir}" ]]; then
        echo "WARNING: Functional directory not found."
        continue
    fi

    # Check transformation file
    if [[ ! -s "${Transform}" ]]; then
        echo "WARNING: Transformation file not found."
        echo "${Transform}"
        continue
    fi

    # ==============================================
    # 4. Transform category T-maps
    # ==============================================

    for category in "${categories[@]}"; do

        Input_file="${Func_dir}/${subjID}_${category}_Tstat.nii.gz"

        Output_file="${Func_dir}/${subjID}_space-${Space}_${category}_Tstat.nii.gz"

        # Check input file
        if [[ ! -s "${Input_file}" ]]; then
            echo "WARNING: Missing ${Input_file}"
            continue
        fi

        # Skip existing output
        if [[ -s "${Output_file}" ]]; then
            echo "SKIP: ${category} already transformed."
            continue
        fi

        echo "Transforming ${subjID}: ${category}"

        # Apply transformation
        if antsApplyTransforms \
            -d 3 \
            -e 0 \
            -i "${Input_file}" \
            -r "${Reference}" \
            -t "${Transform}" \
            -n Linear \
            --default-value 0 \
            --float 1 \
            -o "${Output_file}"; then

            echo "SUCCESS: ${category}"

        else

            echo "ERROR: Transformation failed for ${category}"
            rm -f "${Output_file}"

        fi

    done

    echo "Finished ${subjID}"
    echo ""

done < "${Subject_list}"

echo "=========================================="
echo "All subjects processed."
echo "=========================================="
