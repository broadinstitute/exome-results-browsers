import hail as hl

from data_pipeline.input_validation import InputTableContract

VARIANT_ANNOTATIONS_SCHEMA = hl.tstruct(
    locus=hl.tlocus("GRCh38"),
    alleles=hl.tarray(hl.tstr),
    variant_id=hl.tstr,
    gene_id=hl.tstr,
    transcript_id=hl.tstr,
    consequence=hl.tstr,
    gene_name=hl.tstr,
    hgvsc=hl.tstr,
    hgvsp=hl.tstr,
    cadd=hl.tfloat64,
    revel=hl.tfloat64,
)

# Leave row_count and categorical_values unset: preflight scans every row for them, and the WGS tables are too
# large to scan on each prepare_datasets run.
INPUT_CONTRACT = {
    "ces_variant_results_path": InputTableContract(
        key=("locus", "alleles"),
        row_schema=hl.tstruct(
            locus=hl.tlocus("GRCh38"),
            alleles=hl.tarray(hl.tstr),
            variant_id=hl.tstr,
            dataset=hl.tstr,
            ancestry=hl.tstr,
            ac_pd=hl.tarray(hl.tint32),
            an_pd=hl.tint32,
            af_pd=hl.tarray(hl.tfloat64),
        ),
    ),
    "ces_variant_annotations_path": InputTableContract(
        key=("locus", "alleles"),
        row_schema=VARIANT_ANNOTATIONS_SCHEMA,
    ),
    "wgs_variant_results_path": InputTableContract(
        key=("locus", "alleles"),
        row_schema=hl.tstruct(
            locus=hl.tlocus("GRCh38"),
            alleles=hl.tarray(hl.tstr),
            variant_id=hl.tstr,
            dataset=hl.tstr,
            ancestry=hl.tstr,
            ac_pd=hl.tarray(hl.tint32),
            an_pd=hl.tint32,
            af_pd=hl.tarray(hl.tfloat64),
            ac_ctrl=hl.tarray(hl.tint32),
            an_ctrl=hl.tint32,
            af_ctrl=hl.tarray(hl.tfloat64),
            ac_psp=hl.tarray(hl.tint32),
            an_psp=hl.tint32,
            af_psp=hl.tarray(hl.tfloat64),
            ac_dlb=hl.tarray(hl.tint32),
            an_dlb=hl.tint32,
            af_dlb=hl.tarray(hl.tfloat64),
            ac_msa=hl.tarray(hl.tint32),
            an_msa=hl.tint32,
            af_msa=hl.tarray(hl.tfloat64),
            ac_other=hl.tarray(hl.tint32),
            an_other=hl.tint32,
            af_other=hl.tarray(hl.tfloat64),
        ),
    ),
    "wgs_variant_annotations_path": InputTableContract(
        key=("locus", "alleles"),
        row_schema=VARIANT_ANNOTATIONS_SCHEMA,
    ),
}
