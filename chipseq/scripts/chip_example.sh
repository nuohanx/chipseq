#!/bin/bash 

# before get started, make sure the fastq file is ready, and make distinguishable name
# make postional argument 
# give a memorizable name 
ref=${0}
fq=${1}

# naming the output file by `basename`
base=`basename ${fq} .fastq.gz`
reference=`basename ${ref} .fasta`

# make output directories if it doesn't exist
mkdir -p chipseq/results/fastqc
mkdir -p chipseq/results/bowtie2

# instruction on storing the output files for qc and bowtie2
fastqc_out=chipseq/results/fastqc
bowtie_result=chipseq/results/bowtie2

# output file names
bowtie2_index=chipseq/results/bowtie2/${reference}_index.bt2 
# --sra-acc to fetch from NCBI database
align_sam=chipseq/results/bowtie2/${base}.sam
align_bam=chipseq/results/bowtie2/${base}.bam
align_sorted=chipseq/results/bowtie2/${base}_sorted.bam
align_final=chipseq/results/bowtie2/${base}_final.bam

# load require modules
# check the hpc environment 
module load fastqc/0.11.3
module load bowtie2/2.2.9
module load samtools/1.9
# module load trimmomatic
module load sambamba/0.7.1

echo "Analysis starting on ${base}"
echo "FastQC analysis of ${base}"

# analysis part:
# Run FastQC and place the output to the appropriate folder 
fastqc -o ${fastqc_out} ${fq}

echo "Bowtie2 alignment on ${base}"

# bowtie2
# indexing the reference genome 
bowtie2-build reference -o ce10
# alignment 
bowtie2 -p 2 -q --local -x ce10 -U ${fq} -S ${align_sam} 

echo "Covert SAM to BAM for ${base}"
#samtools
samtools view -h -S -b -o ${align_bam} ${align_sam}
echo "Remove SAM for ${base}"
rm ${align_sam}

echo "Sorting the BAM files on ${base}"
samtools sort ${align_bam} -o ${align_sorted}

#Filter out duplicates
# sambamba view -h -t 2 -f bam -F "[XS]"

# Create indices for all the bam files for visualizaiton and QC 
samtools index ${align_final}

echo "The analysis of ${base} is done."

