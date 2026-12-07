
#!/bin/bash

set -euo pipefail

# ==================================================
# 1. Define paths
# ==================================================

Input_dir="/Volumes/T7/GLM_T1/output_rerun"
Output_dir="/Volumes/T7/GLM_T1/Share_individual_T_and_Beta"
Subject_list="/Volumes/T7/GLM_T1/subjList.txt"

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
# 3. Create output directories
# ==================================================

mkdir -p "${Output_dir}/func"
mkdir -p "${Output_dir}/anat"

# ==================================================
# 4. Loop through subjects
# ==================================================

while read -r subjID || [[ -n "${subjID}" ]]; do

    # Remove Windows carriage return
    subjID="${subjID//$'\r'/}"

    # Skip empty lines and comments
    [[ -z "${subjID}" || "${subjID}" == \#* ]] && continue

    # Add sub- prefix if necessary
    if [[ "${subjID}" != sub-* ]]; then
        subjID="sub-${subjID}"
    fi

    echo "=========================================="
    echo "Processing ${subjID}"
    echo "=========================================="

    # Subject-specific input directory
    Input_subj_dir="${Input_dir}/${subjID}"

    # REML statistics and anatomical image
    Stats_file="${Input_subj_dir}/stats_no_smooth.${subjID}_REML+orig"
    T1_file="${Input_subj_dir}/T1.nii.gz"

    # Subject-specific output directories
    Func_subj_dir="${Output_dir}/func/${subjID}"
    Anat_subj_dir="${Output_dir}/anat/${subjID}"

    mkdir -p "${Func_subj_dir}"
    mkdir -p "${Anat_subj_dir}"

    # Check AFNI statistics file
    if [[ ! -f "${Stats_file}.HEAD" ]] || \
       [[ ! -f "${Stats_file}.BRIK.gz" && \
          ! -f "${Stats_file}.BRIK" ]]; then

        echo "WARNING: Missing REML stats for ${subjID}"

    else

        # ==========================================
        # 5. Extract category-specific maps
        # ==========================================

        for category in "${categories[@]}"; do

            echo "Extracting ${category}"

            # Define sub-brick labels
            Beta_label="${category}#0_Coef"
            Tstat_label="${category}#0_Tstat"

            # Obtain sub-brick indices
            Beta_index=$(3dinfo -label2index \
                "${Beta_label}" "${Stats_file}")

            Tstat_index=$(3dinfo -label2index \
                "${Tstat_label}" "${Stats_file}")

            # Check whether both sub-bricks exist
            if [[ ! "${Beta_index}" =~ ^[0-9]+$ || \
                  ! "${Tstat_index}" =~ ^[0-9]+$ ]]; then

                echo "WARNING: Missing labels for ${category}"
                continue

            fi

            # Extract Beta map
            3dTcat \
                -prefix "${Func_subj_dir}/${subjID}_${category}_Beta.nii.gz" \
                "${Stats_file}[${Beta_index}]"

            # Extract T-statistic map
            3dTcat \
                -prefix "${Func_subj_dir}/${subjID}_${category}_Tstat.nii.gz" \
                "${Stats_file}[${Tstat_index}]"

        done

    fi

    # ==============================================
    # 6. Copy anatomical image
    # ==============================================

    # if [[ -f "${T1_file}" ]]; then

    #     cp "${T1_file}" "${Anat_subj_dir}/T1.nii.gz"

    #     echo "T1 image copied successfully."

    # else

    #     echo "WARNING: Missing T1 image for ${subjID}"

    # fi

    echo "Finished processing ${subjID}"
    echo ""

done < "${Subject_list}"

echo "=========================================="
echo "Batch processing finished."
echo "=========================================="
