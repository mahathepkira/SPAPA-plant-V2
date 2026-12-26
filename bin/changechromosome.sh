#!/bin/bash

FILE=$1

cut -f1 ${FILE}.bimRaw | uniq | awk -F"\t" -vOFS="\t" '{print $0,NR}' > listuniqchrchange.txt && \
	awk 'BEGIN{FS="\t";OFS="\t"}; FNR==NR{myfile2[$1]=$2; next}; FNR>=1{if(myfile2[$1]){print $1, myfile2[$1],$2,$3,$4,$5,$6}else{print $1,$2,
$3,$4,$5,$6,$7}}' listuniqchrchange.txt ${FILE}.bimRaw > ${FILE}.bim1 && \

cut -f2- ${FILE}.bim1 > ${FILE}.bim