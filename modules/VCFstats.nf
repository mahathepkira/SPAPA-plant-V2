include './nbt/utils'

process VCFstats {

  tag { "${fileId}" }

  publishDir "${params.output}/${workflowName(task)}"
  publishDir "${params.s3output}/${workflowName(task)}"

  input:
  tuple val(fileId), file(vcf)

  output:
  file("*.frq")
  file("*.lmiss")
  file("*.TsTv.summary")
  file("*.summary")
  file("*.csv")
  script:
  prefix=vcf.baseName

  """
  vcftools --gzvcf "$vcf" --freq --out "${prefix}"
  vcftools --gzvcf "$vcf" --missing-site --out "${prefix}"
  vcftools --gzvcf "$vcf" --TsTv-summary --out "${prefix}"
  zcat "$vcf" | vcf-annotate --fill-type | grep -oP "TYPE=\\w+" | sort | uniq -c > "${prefix}.summary"
  python /nbt_main/home/lattapol/nextflow-Callvariants/bin/create_AF_his.py ${prefix}.frq
  python /nbt_main/home/lattapol/nextflow-Callvariants/bin/create_lmiss_his.py ${prefix}.lmiss  
  """
}



process VCFstats_bcftools {

  tag { "${fileId}" }

  publishDir "${params.output}/${workflowName(task)}"
  publishDir "${params.s3output}/${workflowName(task)}"

  input:
  tuple val(fileId), file(vcf)

  output:
  file("*.freq")
  file("*.missing")
  file("*.TsTv.summary")
  file("*.summary")
 // file("*.csv")
  script:
  prefix=vcf.baseName

  """
  tabix ${vcf} 
  printf "CHROM\tPOS\tREF\tALT\tAC\tAN\tAF\n" > "${prefix}.freq"
  bcftools +fill-tags "$vcf" -Ou -- -t AF,AC,AN \
    | bcftools query -f '%CHROM\t%POS\t%REF\t%ALT\t%AC\t%AN\t%AF\n' \
    >> "${prefix}.freq"

  printf "CHROM\tPOS\tREF\tALT\tN_MISSING_RATE\n" > "${prefix}.missing" 
  bcftools +fill-tags "$vcf" -Ou -- -t F_MISSING \
    | bcftools query -f '%CHROM\t%POS\t%REF\t%ALT\t%F_MISSING\n' \
    >> "${prefix}.missing"

  bcftools +fill-tags "$vcf" -Ou -- -t TYPE \
    | bcftools query -f '%TYPE\n' \
    | sort | uniq -c \
    > "${prefix}.summary"

  bcftools stats "$vcf" > "${prefix}.stats"
  grep "ST" "${prefix}".stats > "${prefix}".TsTv.summary
  """
}
