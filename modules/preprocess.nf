process QualityControlByPLINK {

  tag { key }

  input:
  tuple key, file(bed), file(bim), file(fam)

  output:
  tuple key, file("${prefix}.clean.bed"), file("${prefix}.clean.bim"), file("${prefix}.clean.fam")

  script:
  prefix=bed.baseName
  """
  plink --bfile $prefix \
    --geno ${params.geno} \
    --maf ${params.maf} \
    --make-bed \
    --allow-extra-chr \
    --out ${prefix}.clean \

  """
}

process QualityControlByBCFtools {

  tag { key }

  input:
  tuple key, file(vcfgz)

  output:
  tuple key, file("${prefix}.clean.vcf.gz")

  script:
  prefix=vcfgz.baseName
  """
  bcftools view -i 'MAF >= ${params.maf} && F_MISSING <= ${params.geno}' \
    -Oz -o ${prefix}.clean.vcf.gz ${vcfgz}
  """
}

process PruneLDByPLINK {

  tag { key }

  input:
  tuple key, file(bed), file(bim), file(fam)
  output:
  tuple val(key), file("${prefix}.final.bed"), file("${prefix}.final.bim"), file("${prefix}.final.fam")

  script:
  prefix=bed.baseName
  """
  plink --bfile ${prefix} --indep-pairwise ${params.window} ${params.slide} ${params.ld} --allow-extra-chr --out ${prefix}.pruneLD

  plink --bfile ${prefix} --extract ${prefix}.pruneLD.prune.in --make-bed --allow-extra-chr --out ${prefix}.final
  """
}

process PruneLDByBCFtools {

  tag { key }

  input:
  tuple key, file(vcfgz)

  output:
  tuple key, file("${prefix}.final.vcf.gz")

  script:
  prefix=vcfgz.baseName
  """
  bcftools +prune ${vcfgz} -m ${params.ld} -w ${params.window} -N maxAF -Oz -o ${prefix}.final.vcf.gz
  """
}

