# Download and Installation Guide

    Attention: This information is outdated. We will be updating this Wiki soon!

ROOT-Sim is completely Open Source, therefore no binaries are being distributed.

There are two main ways to get your hands on a copy of ROOT-Sim. We provide a direct link to a tarball containing the latest stable version, which you can later expand, compile and install. Otherwise, you can get (read-only) access to our svn repository, to check out the latest trunk version.

## Getting the Source Code

If you want to browse the full ROOT-Sim source code, you can point your browser to our online repository.

 

Last stable version

The latest stable ROOT-Sim version is 0.9.0-RC2.

 

Last trunk version through SVN

Please note that ROOT-Sim is an ongoing research project, therefore if you rely on the trunk version, you might find the software in an evolutionary state, which might produce an unstable behaviour.

    svn checkout http://svn.dis.uniroma1.it/svn/hpdcs/root_sim/trunk/

When you are asked for credential, use the following: username: guest password: read

This will give you a read-only access to the trunk repository.


## Installation Guide

### Configuration

ROOT-Sim configuration is performed at installation time. The only dependencies are:
* OpenMPI (>= 1.2.0)
* flex
* bison
No check will be performed on their installation, so please make sure you have all of them installed in your system before installing ROOT-Sim.

Note that supports for the Autonomic/Incremental subsystem rely on machine-dependant code snippets which have been developed only for x86-64 architectures.

### Installation

To install ROOT-Sim, simply run `install.sh` in the untared ROOT-Sim folder, and follow on-screen instructions.

### Usage Guide

After installation has completed, rootsim can be run through the interactive shell:

    $> rootsim

Or using the command line.

Simulation models' source code must be placed in a subfolder of the installation path, which is `./app_layer/src/model_name/` All the source files must appear in one sole directory, no subdirectories are allowed.

Two demo projects are installed:
* PCS: a mobile system workload simulator, develope according to this paper;
* Phold: a synthetic benchmark for the platform.

For further and deeper information on usage, please see [[Usage Guide]]