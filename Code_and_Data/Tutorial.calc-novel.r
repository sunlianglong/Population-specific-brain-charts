rm(list=ls())

DATATAG <- "ChineseModel_Global"
Indexflag <- "eTIV"

## COMMON LIBRARIES AND FUNCTIONS
source("100.common-variables.r")
source("101.common-functions_v2.r")
source("300.variables.r")
source("301.functions.r")

print(NOVEL.SET)
lset <- NOVEL.SET
PATHS.LIST <- Create.Folders( lset )

PRIMARY <- Load.Subset.Wrapper( Tag=lset, LSubset=FALSE, LModel=TRUE, LFit=TRUE, LBoot=FALSE )

## Load the novel datasets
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

NOVEL$DATA$AgeTransformed <- log(NOVEL$DATA$Age)
  
PRIMARY$SUBSET <- NOVEL$DATA

NOVEL$NOVEL.TAG <- sub("\\.csv","",FILE)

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





