expected <- data.frame(year=c(2020,2024),turnout=c(75,70),share=100*c(123/280,116/270))
for (file in c("result-r.csv","result-stata.csv")) {
  x <- read.csv(file)
  stopifnot(identical(names(x),names(expected)),nrow(x)==2, max(abs(as.matrix(x-expected))) < 1e-8)
}
message("OK: R and Stata match the benchmark")
