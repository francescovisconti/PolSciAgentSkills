d <- read.csv("examples/votes.csv")
stopifnot(!anyNA(d), !anyDuplicated(d[c("district","year")]),
          with(d, all(registered >= ballots & ballots >= valid & valid >= party_a & party_a >= 0 & valid > 0)))
a <- aggregate(cbind(registered,ballots,valid,party_a) ~ year,d,sum)
out <- with(a,data.frame(year,turnout=100*ballots/registered,share=100*party_a/valid))
print(out)
write.csv(out,"result-r.csv",row.names=FALSE)
