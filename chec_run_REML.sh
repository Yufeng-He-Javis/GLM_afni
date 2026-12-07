
#!/bin/bash

# ==================================================
# 1. Define paths
# ==================================================

Input_dir="/Volumes/T7/GLM_T1/output_rerun"
Subject_list="/Volumes/T7/GLM_T1/subjList.txt"

# Number of OpenMP threads
export OMP_NUM_THREADS=8

# ==================================================
# 2. Loop through subjects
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

    Input_subj_dir="${Input_dir}/${subjID}"

    echo "=========================================="
    echo "Checking ${subjID}"
    echo "=========================================="

    # Check subject directory
    if [[ ! -d "${Input_subj_dir}" ]]; then
        echo "WARNING: Subject directory not found."
        continue
    fi

    # Enter subject directory
    cd "${Input_subj_dir}" || continue

    # ==================================================
    # 3. Check whether REML results already exist
    # ==================================================

    REML_prefix="stats_no_smooth.${subjID}_REML"
    REML_file="${REML_prefix}+orig"

    if [[ -s "${REML_file}.HEAD" ]] && \
       [[ -s "${REML_file}.BRIK.gz" || -s "${REML_file}.BRIK" ]]; then

        echo "REML results already exist. Skipping ${subjID}."
        continue

    fi

    echo "REML results missing. Checking input files..."

    # ==================================================
    # 4. Check required input files
    # ==================================================

    required_files=(
        X_no_smooth.xmat.1D
        r01_scale_T1_no_smooth.nii
        r02_scale_T1_no_smooth.nii
        r03_scale_T1_no_smooth.nii
        r04_scale_T1_no_smooth.nii
        r05_scale_T1_no_smooth.nii
        full_mask_T1_no_smooth.nii
    )

    missing=0

    for file in "${required_files[@]}"; do

        if [[ ! -s "${file}" ]]; then
            echo "WARNING: Missing ${file}"
            missing=1
        fi

    done

    if [[ ${missing} -eq 1 ]]; then
        echo "Skipping ${subjID} due to missing input files."
        continue
    fi

    # ==================================================
    # 5. Run 3dREMLfit
    # ==================================================

    echo "Running 3dREMLfit for ${subjID}..."

    3dREMLfit \
        -matrix X_no_smooth.xmat.1D \
        -input "r01_scale_T1_no_smooth.nii r02_scale_T1_no_smooth.nii r03_scale_T1_no_smooth.nii r04_scale_T1_no_smooth.nii r05_scale_T1_no_smooth.nii" \
        -mask full_mask_T1_no_smooth.nii \
        -fout \
        -tout \
        -Rbuck "stats_no_smooth.${subjID}_REML" \
        -Rvar "stats_no_smooth.${subjID}_REMLvar" \
        -Rfitts "fitts_no_smooth.${subjID}_REML" \
        -Rerrts "errts_no_smooth.${subjID}_REML" \
        -verb "$@" \
        > "REML_${subjID}.log" 2>&1

done < "${Subject_list}"

echo "=========================================="
echo "All subjects have been checked."
echo "=========================================="
