# Lifespan Brain Charts from the Chinese Population

E-mail: lianglongsun@mail.bnu.edu.cn

<<<<<<< HEAD
This repository provides code and data that support the findings of the article entitled "Population-specific brain charts reveal Chinese-Western differences in neurodevelopmental trajectories" by Sun et al. (https://www.biorxiv.org/content/10.1101/2025.06.17.659820v1.full)
=======
This repository provides code and source data that support the findings of the article entitled "Population-specific brain charts reveal Chinese-Western differences in neurodevelopmental trajectories" by Sun et al., (2025) bioRxiv, https://www.biorxiv.org/content/10.1101/2025.06.17.659820v1
>>>>>>> 5d271caeaa35b4d4083e7a4fe7945ec202528088


### **Code**
#### **1. Quality control**
Details regarding the quality control procedures can be found in our previous publication: [Sun et al., 2025](https://www.nature.com/articles/s41593-025-01907-4) <sup>[1]</sup>.
- Quality control for raw images: MRIQC v0.15.0 <sup>[2]</sup> (https://github.com/nipreps/mriqc) 
- The tutorial of visual-check quality control: https://github.com/sunlianglong/BrainChart-FC-Lifespan/tree/main/QC
#### **2. Data processing**
- QuNex v0.93.2 <sup>[3]</sup> (https://gitlab.qunex.yale.edu/)
- HCP pipeline v4.4.0-rc-MOD-e7a6af9 <sup>[4]</sup> (https://github.com/Washington-University/HCPpipelines/releases)
- Freesurfer v6.0.0 <sup>[5]</sup> (https://surfer.nmr.mgh.harvard.edu/)
- dHCP structural pipeline v1 <sup>[6]</sup> (https://github.com/BioMedIA/dhcp-structural-pipeline)
- iBEAT pipeline v1.0.0 <sup>[7]</sup> (https://github.com/iBEAT-V2/iBEAT-V2.0-Docker)
#### **3. Normative Modeling**
> Betlehem et al. <sup>[8]</sup> provided a robust GAMLSS framework for modeling lifespan trajectories of the human brain. The brain chart modeling component in our work was adapted from this framework. We gratefully acknowledge the contributions of Betlehem et al. for their efforts in developing this framework.
  - R function for GAMLSS model specification and estimation
  - R v4.2.0 (https://www.r-project.org)
  - GAMLSS package v5.4-3 (https://www.gamlss.com/)
  - Brain chart modelling framework (https://github.com/brainchart/Lifespan)
#### **4. Visualization**
- R v4.2.0 (https://www.r-project.org)
- ggplot2 package v3.4.2 (https://ggplot2.tidyverse.org/)
- Figure-Plot_Data_distribution.r
  - Plots the uncorrected raw data distribution across 0–100 years.
- Figure-Plot_Growth-Curve_and_Growth-Rate.r
  - Visualizes the lifespan growth trajectories and corresponding rates across ages 0–100 years.
- Figure-Plot_Boot.r
  - Illustrates the confidence intervals of the lifespan growth trajectories and rates across ages 0–100 years.
- Figure-Plot_DK_atlas.r
  - Displays the data distribution mapped onto the Desikan-Killiany (DK) atlas.
- Figure-Plot_Subcortical_Atlas.r
  - Displays the data distribution mapped onto the subcortical atlas.

### **Data Resource** 
  - Contains the pretrained Chinese-specific lifespan normative models for all 296 structural phenotypes.

All preprocessing and GAMLSS modeling were benchmarked on a high-performance computing cluster using a single CPU core. The preprocessing of one subject required approximately 16 hours, and the fitting of a single phenotype with the GAMLSS model took about 30 minutes. The computing node was equipped with 56 cores (Intel® Xeon® Gold 6258R Processor @ 2.7 GHz), 192 GB RAM, and an InfiniBand interconnect (100 Gbps, DDR4).


### **Tutorial for Estimating Individual Deviation Scores on New Data**

In our study, we employed an alternative transfer framework proposed by Bethlehem et al. to assess the reliability of predictive performance differences between the Chinese and Western normative models. Briefly, this method estimates study-specific random-effect offsets for a new dataset using maximum likelihood estimation, conditional on the fixed effects from the original GAMLSS model. For full methodological details, please refer to Bethlehem et al.

Because this approach only re-estimates the random offsets at the study level—without retraining the entire normative model—it significantly reduces computational burden and enhances practical applicability in real-world research settings. However, we caution against applying this method to small datasets. As emphasized in Bethlehem et al., the reliability of the transfer procedure stabilizes when the number of healthy individuals used for refitting exceeds 100 participants.

Here, we provide this tutorial (using *total intracranial volume* as an example) to guide researchers in applying our Chinese-specific lifespan normative model to estimate individual deviation scores for both Chinese healthy individuals and clinical populations. The associated code is adapted from https://github.com/sunlianglong/Population-specific-brain-charts
. This model and tutorial are intended solely for academic research purposes.




#### **1. Prepare the Data**

Since the Chinese-specific normative models were developed based on unified quality control and preprocessing procedures, we strongly recommend that researchers **follow the same data processing protocols**—tailored to the participants’ age range—to derive the structural phenotypes for their samples:
- For participants aged 0–2 years, use the iBEAT pipeline.
- For participants aged 2–100 years, use the HCP pipeline with FreeSurfer v6.0.0, or FreeSurfer v6.0.0.
> ⚠️ Note: These models have not been tested on data processed with other pipelines.

We provide a dummy input table as a template. You will need to update the following columns based on your dataset:
- **Age**: Expressed in days (e.g., 20 years = 280 + 20×365 = 7820 days; 280 represents 40 gestational weeks).
- **Sex**: Female or Male.
- **Study**: Site identifier.
- **SubID**: subject ID.
- **eTIVTransformed**: The structural phenotype of interest (e.g., *total intracranial volume*). The column name should reflect the phenotype used.

The phenotype values must be scaled according to the rules described below.

```R
# Flag denotes the category of the phenotype, whereas IndexTag specifies the corresponding phenotype name.

ZZScore <- 1
if (Flag == "Global" && !IndexTag %in% c("TotalThickAvg", "TotalFoldInd")) {
  ZZScore <- 10000
} else if (Flag %in% c("Sub", "DK34_GrayVol", "DK34_SurfArea")) {
  ZZScore <- 100
}
```

#### **2. Load the Pretrained Models**

> Set the Code directory as the working environment and load the corresponding pretrained models from the appropriate subdirectories within the Model folder.
> 
``` R
rm(list=ls())

DATATAG <- "ChineseModel_Global"
Indexflag <- "eTIV"

# COMMON LIBRARIES AND FUNCTIONS
source("100.common-variables.r")
source("101.common-functions_v2.r")
source("300.variables.r")
source("301.functions.r")

print(NOVEL.SET)
lset <- NOVEL.SET
PATHS.LIST <- Create.Folders( lset )

PRIMARY <- Load.Subset.Wrapper( Tag=lset, LSubset=FALSE, LModel=TRUE, LFit=TRUE, LBoot=FALSE )
```

#### **3. Load the Data From the New Site**

> Load the new data (CSV) and format it as required.

``` R
NOVEL <- Load.Subset.Wrapper( Tag=lset, LModel=FALSE, LFit=TRUE )

FILE <- list.files( PATHS.LIST$NOVEL, pattern="Chinese_.*\\.csv" )  # assuming only one files
print(FILE)

NOVEL$DATA <- read_csv(file.path(PATHS.LIST$NOVEL,"Chinese_Test.csv"))
NOVEL$DATA <- as.data.frame(NOVEL$DATA)
NOVEL$DATA$Study <- as.factor(NOVEL$DATA$Study)
NOVEL$DATA$Sex <- as.factor(NOVEL$DATA$Sex)
NOVEL$DATA$Study <- as.factor(NOVEL$DATA$Study)
NOVEL$DATA$dx <- as.factor(NOVEL$DATA$dx)
NOVEL$DATA$SubID <- as.factor(NOVEL$DATA$SubID)
NOVEL$DATA$INDEX.TYPE <- as.factor(NOVEL$DATA$INDEX.TYPE)

NOVEL$DATA$AgeTransformed <- log(NOVEL$DATA$Age) # Log-transform age
  
PRIMARY$SUBSET <- NOVEL$DATA

NOVEL$NOVEL.TAG <- sub("\\.csv","",FILE)

```

#### **4. Adjusted the Model**

> Estimate random effects using the new data and save the adjusted model
> 
``` R
NOVEL$DATA.PRED <- Apply.Param(NEWData=NOVEL$DATA,
                               FITParam=PRIMARY$FIT.EXTRACT$param,
                               Reference.Holder=PRIMARY,
                               Pred.Set=NULL, Prefix="", Add.Moments=FALSE, Add.Normalise=FALSE, Add.Derivative=FALSE, MissingToZero=TRUE,
                               verbose=FALSE )

NOVEL$SUBSET <- NOVEL$DATA.PRED[ attr(NOVEL$DATA.PRED,"logical.selectors")$REFIT.VALID, ]

EXPANDED <- Calc.Expanded(NewData=NOVEL$SUBSET,
                          Cur.Param=PRIMARY$FIT.EXTRACT$param,
                          Missing=attr(NOVEL$DATA.PRED,"missing.levels") )
cat( sprintf("Refitting using %i novel observations\n",NROW(NOVEL$SUBSET)) )            

EXPANDED.PATH <- file.path( PATHS.LIST$NOVEL, NOVEL$NOVEL.TAG)

if( !dir.exists(EXPANDED.PATH) ) {
  dir.create(EXPANDED.PATH)
}

saveRDS(object=list(param=EXPANDED,summary=NULL),
        file=file.path(EXPANDED.PATH,"FIT.EXPANDED.rds"))
```

#### **5. Predicted the Centile Scores for Participants in the New Site**

``` R
NOVEL$DATA.PRED <- Apply.Param(NEWData=NOVEL$DATA,
                               Reference.Holder=PRIMARY,
                               FITParam=EXPANDED,
                               Pred.Set=c("l025"=0.025,"l250"=0.250,"m500"=0.5,"u750"=0.750,"u975"=0.975),
                               Prefix="",
                               Add.Moments=FALSE, ## does not make sense for observations
                               Add.Normalise=TRUE,
                               Add.Derivative=FALSE,  ## does not make sense for observations
                               MissingToZero=TRUE, NAToZero=TRUE,
                               verbose=FALSE )

saveRDS(object=NOVEL$DATA.PRED,
        file=file.path(EXPANDED.PATH,"DATA.PRED.rds"))
```


### Reference
[1] Sun, L., et al. Human lifespan changes in the brain’s functional connectome. *Nat Neurosci* **28**, 891–901 (2025).

[2] Esteban, O., et al. MRIQC: Advancing the automatic prediction of image quality in MRI from unseen sites. *PLoS One* **12**, e0184661 (2017).

[3] Ji, J.L., et al. QuNex—An integrative platform for reproducible neuroimaging analytics. *Frontiers in Neuroinformatics* **17** (2023).

[4] Glasser, M.F., et al. The minimal preprocessing pipelines for the Human Connectome Project. *Neuroimage* **80**, 105-124 (2013).

[5] Dale, A.M., Fischl, B., Sereno, M.I. Cortical surface-based analysis. I. Segmentation and surface reconstruction. *Neuroimage* **9**, 179-194 (1999).

[6] Makropoulos, A., et al. The developing human connectome project: A minimal processing pipeline for neonatal cortical surface reconstruction. *Neuroimage* **173**, 88-112 (2018).

[7] Wang, L., et al. iBEAT V2.0: a multisite-applicable, deep learning-based pipeline for infant cerebral cortical surface reconstruction. *Nat Protoc* **18**, 1488-1509 (2023).

[8] Bethlehem, R.A.I., et al. Brain charts for the human lifespan. *Nature* **604**, 525-533 (2022).




## License
<a rel="license" href="http://creativecommons.org/licenses/by-nc-nd/4.0/"><img alt="Creative Commons License" style="border-width:0" src="https://i.creativecommons.org/l/by-nc-nd/4.0/88x31.png" /></a><br />This work is licensed under a <a rel="license" href="http://creativecommons.org/licenses/by-nc-nd/4.0/">Creative Commons Attribution-NonCommercial-NoDerivatives 4.0 International License</a>.






