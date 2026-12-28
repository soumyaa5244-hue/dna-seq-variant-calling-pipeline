DNA-Seq Steps:

STEP-1 DOWNLOADING THE RAW SEQUENCING DATA

###Downloading raw sequencing data from SRA NCBI (paired end or single end)

### Open SRA NCBI > Type Variant Analysis > Selected the accession number- ERR2356709(paired ends) > open the ENA browser in another tab > type ERR2356709 in the enter accession number section > In the Run section scroll to the read files section > copy the fastq.gz file link > paste it in the terminal of dna seq directory

wget ftp://ftp.sra.ebi.ac.uk/vol1/fastq/ERR235/009/ERR2356709/ERR2356709_1.fastq.gz
wget ftp://ftp.sra.ebi.ac.uk/vol1/fastq/ERR235/009/ERR2356709/ERR2356709_2.fastq.gz

##Extract the fastq files
gunzip ERR2356709_1.fastq.gz ERR2356709_2.fastq.gz
or
## Extrat all the gz file in the folder
gunzip*.gz

STEP-2 QUALITY CONTROL WITH FastQC

## Install fastqc if not install
## sudo apt-get install fastqc

## Check the quality of the raw paired-end reads
fastqc ERR2356709_1.fastq ERR2356709_2.fastq

## Or run fastqc on the fastq files
fastqc*.fastq

STEP-3 Adapter Trimming with Fastp

## Install fastp for adapter trimming
## sudo apt-get install fastp
## fastp --help

## -i, --in1                            read1 input file name (string [=])
   -o, --out1                           read1 output file name (string [=])
   -I, --in2                            read2 input file name (string [=])
   -O, --out2                           read2 output file name (string [=])
  --adapter_fasta                       specify a FASTA file to trim both read1 and read2 (if PE) by all the sequences in this FASTA file (string [=]
  -l, --length_required                 reads shorter than length_required will be discarded, default is 15. (int [=15])
  -q, --qualified_quality_phred         the quality value that a base is qualified. Default 15 means phred quality >=Q15 is qualified. (int [=15])
  -w, --thread                          worker thread number, default is 3 (int [=3])
  -h, --html                            the html format report file name (string [=fastp.html])

Illumina Universal Adapter				AGATCGGAAGAG
Illumina Small RNA 3' Adapter				TGGAATTCTCGG
Illumina Small RNA 5' Adapter				GATCGTCGGACT
Nextera Transposase Sequence				CTGTCTCTTATA
PolyA							AAAAAAAAAAAA
PolyG							GGGGGGGGGGGG


### Make a adapter fasta file using touch command and write all the below sequences inside the files.

>Over_seq1_1
CTAGCCCTCAATCCCTGACCCTGCAAGGTGGAATTCTCGGGTGCCAAGGA
>Over_seq2_1
TGGGACTAGCATGCTGACCCTGCAAGGTGGAATTCTCGGGTGCCAAGGAA
>Adapter_1_1(Illumina Small RNA 3' Adapter)
TGGAATTCTCGG
>Adapter_2_1(PolyA)
AAAAAAAAAAAA
>Over_seq\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\_2
CCTTGCAGGGTCAGGGATTGAGGGCTAGAGATCGGAAGAGCGTCGTGTAG
>Over\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\_seq1\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\_2
CCTTGCAGGGTCAGCATGCTAGTCCCAAGATCGGAAGAGCGTCGTGTAGG
>Adapter\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\_1\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\_2(Illumina Universal Adapter)
AGATCGGAAGAG
>Adapter\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\_2\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\\_2(PolyA)
AAAAAAAAAAAA


## Run fastp to trim the adapters and filter the reads

fastp -i ERR2356709_1.fastq -o Trim_ERR2356709_1.fastq \
      -I ERR2356709_2.fastq -O Trim_ERR2356709_2.fastq \
     --adapter_fasta adapter_list.fasta \
     -l 50 -q 30 --thread 2 \
     --html fastp_report_ERR2356709_html
                    OR
fastp -i ERR2356709_1.fastq -o Trim_ERR2356709_1.fastq -I ERR2356709_2.fastq -O Trim_ERR2356709_2.fastq -q 30 --adapter_fasta adapter_list.fasta

## Output= trimmed fastq files + html reports

STEP-4 Quality check of the trimmed reads

##  fastqc Trim_ERR2356709_1.fastq Trim_ERR2356709_2.fastq

STEP-5 Alignment to reference genome(BWA)
## Install BWA if not installed
sudo apt-get install bwa

##Download reference genome (chr-17)
## wget -c https://hgdownload.gi.ucsc.edu/goldenPath/hg38/chromosomes/chr17.fa.gz

##Uncompressed reference genome
##gunzip chr17.fa.gz
 
##Create reference index for alignment
##bwa index -a bwtsw chr17.fa

##Aligned paired end reads
##bwa mem -t 2 chr17.fa Trim_ERR2356709_1.fastq Trim_ERR2356709_2.fastq > bwa_ERR2356709.bam

STEP-6 SORT AND PROCESS BAM FILE USING SAMTOOLS

# Install samtools
sudo apt-get install samtools

# Sort BAM file
samtools sort bwa_ERR2356709.bam > sorted_ERR2356709.bam

# (Optional) Convert BAM to SAM
samtools view sorted_ERR2356709.bam > sorted_ERR2356709.sam

STEP-7 REMOVING PCR DUPLICATES

### samtools rmdup -sS sorted_ERR2356709.bam rmdup_ERR2356709.bam

STEP-8 Prepare FILES FOR GATK using PICARD-TOOLS

# Covert reference genome into PICARD COMPATIBLE FORMAT

######picard-tools CreateSequenceDictionary R=chr17.fa O=chr17**.dict**

#Convert unique reads into picard compatible BAM format:

picard-tools AddOrReplaceReadGroups \
   I=rmdup_ERR2356709.bam \
   O=picard_output.bam \
   RGLB=lib1 RGPL=illumina RGPU=unit1 RGSM=ERR2356709 \
   SORT_ORDER=coordinate CREATE_INDEX=true \
   VALIDATION_STRINGENCY=LENIENT

STEP -9 VAriant Calling using GATK:

####wget -c https://github.com/broadinstitute/gatk/releases/download/4.3.0.0/gatk-4.3.0.0.zip

###Creat fai.index for reference genome

## samtools faidx chr17.fa

##java -jar /mnt/c/Users/Lenovo/OneDrive/Desktop/Comp_Bio/My_first_DNA_Seq/gatk-4.3.0.0/gatk-4.3.0.0/gatk-package-4.3.0.0-local.jar \
HaplotypeCaller \
-R chr17.fa \
-I picard_output.bam \
-O GATK_output.vcf
