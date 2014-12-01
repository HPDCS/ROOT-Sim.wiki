![](http://www.dis.uniroma1.it/~hpdcs/ROOT-Sim/rootsim.png)
#  The ROme OpTimistic Simulator
_An Open Source General Purpose Optimistic Simulation Platform_

## The Project

The ROme OpTimistic Simulator is an x86-64 Open Source, parallel/distributed simulation platform developed using C/POSIX technology, which is based on a simulation kernel layer that ultimately relies on MPI for data exchange across different kernel instances. The platform transparently supports all the mechanisms associated with parallelization (e.g., mapping of simulation objects on different kernel instances) and optimistic synchronization (e.g., state recoverability).

The programming model supported by ROOT-Sim allows the simulation-model developer to use a simple application-callback function named ProcessEvent() as the event handler, whose parameters determine which simulation object is currently taking control for processing its next event, and where the state of this object is located in memory. In ROOT-Sim, a simulation object is a data structure, whose state can be scattered on dynamically allocated memory chunks, hence the memory address passed to the callback locates a top level data structure implementing the object state-layout.

This wiki is intended as a means to disseminate information about ROOT-Sim internals, the offered functionalities and the supported programming model, and to provide access to a repository where source code and manual/guide documentation can be downloaded.

ROOT-Sim's development started as a research project, and is currently run by the High Performance and Dependable Computing Systems group at Dipartimento di Ingegneria Informatica, Automatica e Gestionale, Sapienza, University of Rome.

## Bugs and Contacts
If you appear to have found a bug when using ROOT-Sim, if you want to submit any patch or suggestion, if you want to collaborate with us, feel free to open issues here on GitHub.

## Change Log

### 31/07/2013:  ROOT-Sim 0.9.0-RC2 [[download](http://www.dis.uniroma1.it/~hpdcs/ROOT-Sim/stable/rootsim-0.9.0-rc2.tar.bz2)]
* Second Release Version
* Code has been highly refactored
* Bugfixes in memory management
* Most internal operations have been optimized

### 19/12/2011: ROOT-Sim 0.9.0-RC1 [[download](http://www.dis.uniroma1.it/~hpdcs/ROOT-Sim/stable/rootsim-0.9.0-rc1.tar.bz2)]

* First Release Version
* Supported subsystems are:
    * Dynamic Memory Logger Subsystem
    * Incremental Dynamic Memory Logger Subsystem
    * Autonomic State Management Subsystem
    * Smallest Timestamp First O(n) CPU Scheduler
    * Smallest Timestamp First O(1) CPU Scheduler
    * Global Consistent Snapshot Subsystem


## License & Copyright

ROOT-Sim is developed by the High Performance and Dependable Computing Systems (HPDCS) Group at Sapienza, University of Rome, all the copyrights belong to the Group.

ROOT-Sim is free software; you can redistribute it and/or modify it under the terms of the GNU General Public License as published by the Free Software Foundation; either version 3 of the License, or (at your option) any later version.

ROOT-Sim is distributed in the hope that it will be useful, but WITHOUT ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the GNU General Public License for more details.