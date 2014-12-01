# Usage Guide

ROOT-Sim can be run in three different ways: thorught its internal interactive shell, using configuration scripts, and via the command line. These three modes are discussed in details here.

## ROOT-Sim Interactive Shell

The interactive shell is the simplest way to instruct ROOT-Sim on how to run a simulation model. When entering interactive shell, you can type a sequence of commands in order to set the proper configuration needed to run your simulation model. In addition, you can ask ROOT-Sim to compile a specified Simulation Model in a fashion targeted at executing it on top of the simulator.

The shell can be run by simply typying:

    $> rootsim

The shell accepts several commands:

* `list [what]`: it can be used to display several pieces of information. In particular, depending on [what]'s value:
     * `source`: lists the available sources to be compiled.
     * `app`: lists the available binaries to be run.
     * `config`: lists the current configuration ROOT-Sim will be run with.
* `compile [source]`: starts the compilation of [source]. It must be a valid source, visible from list source
* `set [var] [value]`: sets the configuration variable [var] to [value]
* `unset [var]`: deletes the configuration variable [var].
* `run [app]`: starts the simulation of [app]. It must be a valid application, visible from list app
* `exit`/`quit`: leaves the interactive shell
* `help`: shows contextual help on the supported commands

Through these commands, you can configure ROOT-Sim to simulate model using different subsystems, or having different models' intial conditions, and so on. Provided that you program your model being able to accept runtime parameters, you are given the widest degree of freedom on execution.

 
### Basic Runtime Parameters

ROOT-Sim has the need to know which subsystem the user wants to activate when simulatin a model, and how to configure some internal parameters.

In particular, when you enter the interactive shell, you will find some presets for fundamental configuration variables. Their meaning and their defaults are explained below:

* `np`: The number of Simulation Kernels to be run, that is the total number of instances of the simulator running concurrently on the same simulation model. The legal range is from 1 to max number of available cores, the default is 2.
* `gvt`: The time period to wait before a new GVT calculation is performed (in msec). The lega range is [500, 5000], the default is 1000.
* `gvt_snapshot_cycles`: Number of consecutive GVT calculations before rebuilding a state for temination check. There is no limit on this value, provided that it is non-negative. The default is 2. Consider that, the higher is this number, the longer the user might wait before the simulator notices that the simulation can be stopped.
scheduler: Scheduling algorithm. Valid values are: {stf, star}. The default is stf. For further information on supported scheduling algorithms, see Scheduler
* `ckpt`: State Saving mode. Determines the policy according to which ROOT-Sim takes snapshots of the simulation states. Legal values are: {copy, periodic}, the default is periodic. For further information on the checkpointing subsystem, see state-manager
* `period`: Checkpointing interval. If periodi is selected as State Saving mode, this tells how many events should pass before a snapshot is taken. Legal values are in the range [1, 40], the default is 10. ------> *
* `snapsho`t: Type of snapshot. Tells how ROOT-Sim will take a snapshot. Legal values are {full, incremental, autonomic}, the default is full. For further information see
* `ckpt_mode`: Checkpointing mode. Legal values are {synch, semi_synch}, the default is synch ------> *
* `cktrm_mode`: CCGS manager. Tells how termination predicate check should be performed. Legal values are {incremental, standard}, the default is standard. For further information see
* `nprc`: Number of logical processes simulated. Legal values are in the range [1, 8192], the default is 1024.
* `debug`: Debugging flag. If it's set to 0, a normal execution is run. If it's set to 1, after having initialized the platfom, ROOT-Sim enters an infinite loop, waiting for the user to attach to it using gdb. The default value is 0.

Note that ROOT-Sim's policy is that if a configuration variable is found, which does not belong to its internal configuration, it is passed to the application level software as a payload to the INIT event,




## ROOT-Sim Configuration Files

ROOT-Sim can be instructed about the simulation(s) to be performed using configuration files.

Configuration files are simply ASCII files where commands accepted by the interactive shell are placed one per line. Therefore ROOT-Sim can be launched as follows:

    $> rootsim config-file

In this way, several simulations can be launched at once, and parameters can be easily tuned within the same file. An example of such a file might be the following:

    compile model
    set nprc 2048
    set scheduler star
    set completed-events 10000000
    run model
    set nprc 4096
    run model

Notice how this script calls the compilation of a custom simulation model called `model`, sets some configuration variables (one of which, `completed-events` is not a ROOT-Sim one and therefore is set to control the execution of model) and then starts the execution twice, with a different number of logical processes.




## ROOT-Sim through the command line

ROOT-Sim can be run through the command line as well. The first important thing to do, before running ROOT-Sim, is compiling the application-level software. This can be easily done through a custom `Makefile` which is included with the installation. In particular, compiling a simulation model can be done using the following commands:

    $> cd $ROOTSIM_PATH/app_layer/
    make APP=application

`$ROOTSIM_PATH` is an environment variable created at install time which allows to point directly to the ROOT-Sim installation directory. In the `./app_layer/` subfolder there is a Makefile which accepts as APP the subfolder of `./app_layer/src/` containing all the sources of the simulation model which is to be compiled. Using this Makefile, the compilation of the executable is trivial. Notice that compiling a software for ROOT-Sim is a complex task, which involves calling some ad-hoc routines to trasform the actual application object file. Compiling an application without using this Makefile might be long and difficult, and is strongly discouraged.

ROOT-Sim ultimately relies on openMPI for message passing. Therefore, to launch an application one should use mpirun with the following syntax:

    mpirun -v -np 2 $ROOTSIM_PATH/app_layer/bin/APPLICATION/APPLICATION -gvt 1000 -gvt_snapshot_cycles 2 -scheduler stf -ckpt periodic -period 10 -snapshot full -ckpt_mode synch -cktrm_mode standard -nprc 4 -debug 0

As you can see, this is a standard `mpirun` command. The important parts to be noticed are that the application `mpirun` will handle is placed automatically in the `$ROOTSIM_PATH/app_layer/bin/APPLICATION/` folder, and is itself called `APPLICATION`, where of course `APPLICATION` is the name of the model itself. Additional parameters are the ones required by ROOT-Sim and discussed in section Basic Runtime Parameters. If any additional parameter is passed, it will be hopped by ROOT-Sim to the application-level software as a payload of the `INIT` message, therefore allowing to customize the model's behaviour at runtime.