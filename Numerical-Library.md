ROOT-Sim offers a fully-featured numerical library designed according to the Piece-Wise Determinism Paradigm. The main idea behind this library is that if a Logical Process incurs into a Rollback, the seed which is associated with the random number generator associated with that logical process must be rolled back as well. The numerical library provided by ROOT-Sim transparently does so, while if you rely on a different numerical library, you must implement this feature by hand, if you want that a logical process is always given the same sequence of random numbers, even when the execution is restarted from a previous timestamp.

    double Random(void);

Returns a number in between [0,1], according to a Uniform Distribution

    double Expent(double mean);

Returns a random number according to an Exponential Distribution of mean value mean

    double Normal(void);

Returns a number according to a Normal Distribution with 0-mean

    double Gamma(int ia);

Returns a number according to a Gamma Distribution of Integer Order ia, i.e. a waiting time to the ia-th event in a Poisson process of unit mean.