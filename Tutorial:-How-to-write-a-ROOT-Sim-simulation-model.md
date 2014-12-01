ROOT-Sim exposes a reduced-size set of APIs, which can be easily used to build complex simulation models. If you want to have details on how an application suitable for ROOT-Sim can be written, or if you want to have details on the API, you can always check the ROOT-Sim manpage (by typing man ROOT-Sim) after having installed the simulator.

Here we present a quick overview on ROOT-Sim API and on how a simple simulation model can be implemented in C.

### `void ProcessEvent(int me, time_type now, int event_type, void *content, int size, void *state);`

ProcessEvent is the main application-level callback. A simulation model must implement this function in order to provide control to the application for the actual processing of simulation events.

The arguments passed to this callback are:
* `me`: the global id associated with the Simulation Object which is being scheduled for event execution.
* `now`: the current value of the logical time for event occurrency on that Simulation Object.
* `event_type`: the numerical code determining the type of the event to be processed.
* `content`: the buffer where the event payload will be delivered by the ROOT-Sim kernel (may be NULL in case the event has no payload). NOTE: that buffer should be accessed in read-only mode by the application-level software. Write mode access to that buffer content might yield to undetermined runtime behaviour. Please make your own copy of that buffer's content if you wish to operate in write-mode on it.
* `size`: the size (in bytes) of the event payload, upper bounded by MAX_EVENT_SIZE environment macro.
* `state`: the pointer to the top data structure forming the simulation state layout.

`ProcessEvent` is the sole entry point at application level which is used to schedule the actual events to be simulated. Therefore, it should be implemented using a switch-case construct to demultiplex the various events belonging to the simulation model across the various Simulation Objects.

Upon initialization, ROOT-Sim schedules the special `INIT` event (with numerical code 0) once on each Simulation Object in the interval `[O, nprc - 1]`. This means both that the code should handle this event in the switch-case construct, and that and event with id 0 cannot be used by the application-level code. `INIT` is defined into `ROOT-Sim.h`. The purpose of this event is to allow logical processes to perform initialization operations (such as allocating space for their states). `INIT`'s payload content is not user defined. Instead, it consists of a NULL-terminated array of strings containing all the parameters passed at command line (or via the interactive shell) which do not belong to ROOT-Sim (see rootsim manpage for further details on this). At the same time, size contains the number of elements in this array. In this way, the application-level code can initialize the actual instance of simulation accordingly to the needs.

Other events bring a payload which could be `NULL` or any buffer, and size states what is the size of the current payload, allowing the programmer to use different payloads associated with different events, if needed.

A simulation object is not dispatched again, unless a real application-level event is scheduled for it during the simulation run.

### `void ScheduleNewEvent(int where, time_type timestamp, int event_type, void *content, int size);`

`ScheduleNewEvent` is part of the ROOT-Sim API. It allows the simulation model to generate a new event and inject it into the system, destined at any simulation object. By using this function, the application-level programmer can make the simulation advance at the same logical process, or create interaction between different objects in the system.

The arguments passed to this function are:
* `where`: the global id of the logical processes where the simulation event must be delivered to. This should be in the interval `[0, nprc - 1]`.
* `timestamp`: the logical time when the recipient of the event must execute it at.
* `event_type`: the numerical code for the event to be injected into the system.
* `content`: the pointer to the buffer maintaining the application-defined event payload.
* `size`: the size (in bytes) of the event payload, upper bounded by MAX_EVENT_SIZE environment macro.

The application-level code can is aware of the total number of simulation objects belonging to the current simulation run by using the variable `n_prc_tot` defined into `ROOT-Sim.h`. The value of this variable is set at simulation start-up time (see the `ROOT-Sim.h` manpage for further details).


### `bool OnGVT(int me, void *snapshot);`

`OnGVT` is an application-level callback. Any software implementing a simulation model which is to be run relying on the ROOT-Sim simulation platform must implement this function. By using this callback, the simulation kernels implements a distributed termination check procedure. When the Global Virtual Time (GVT) operation is performed, they ask all the Logical Processes (LPs) whether the simulation (at that particular process) has come to a complete state or not. In the case that all processes reply with a true value, the simulations completes.

The arguments passed to this callback are:
* `me`: the global id associated to the LP which is being scheduled for termination check.
* `snapshot`: the last consistent simulation state, which can be used by the LP to decide whether the simulation can terminate or not.

The distributed termination check can be executed in a standard or incremental fashion. Depending on the `cktrm_mode` runtime parameter, the platform can be instructed to ask all the LPs if they want to halt the simulation every time the GVT is computed, or if an LP should be excluded from the check once it has replied in a positive way.

This difference can be useful to enhance the simulation performance when dealing with models which can have an oscillating termination condition (i.e., there is a certain phase of simulation where a simulation object wants to terminate, and a subsequent phase where it no longer wants to) or a monotone termination condition (i.e., when a process decides to terminate, it will never change its mind), respectively.

Nevertheless, the same implementation for the termination check can be used in both ways, so that the OnGVT function can be left untouched.

`OnGVT` is given a consistent simulation snapshot on a periodic frequency. Therefore, if the simulation model wants to dump on file some statistics, in this function this task can be correctly implemented.

### `void SetState(void *new_state);`

`SetState` is part of ROOT-Sim's API. By definition of the programming model, the simulation state is located into `malloc`'d memory, and the platform silently and transparently restores it to previous one, whenever a rollback operation is performed, due to an inconsistency in the simulation caused by an out-of-order execution of events.

This means that the simulation kernel must be aware of the location of the simulation state. To allow perfect transparency, the first call to `malloc` is considered by the simulation kernel to be the main container of the simulation state. Nevertheless, a programmer might want to perform some other `malloc` operations in the INIT event before actually allocating the state or, during the simulation, might want to allocate a completely new state. If any of these situations are encountered, a call to `SetState` must be performed, in order to inform the simulation kernel that user's requirements are different from the standard one specified in the programming model and to make it able to correctly track changes in the objects' states, needed to correctly perform rollback operations, if needed.



# A minimal example

In this minimal example, one single event is specified, and a state structure containing an event counter is defined. Each Logical Process in the simulation model schedules an event to a random process according to a Uniform distribution, and the times associated with the events are determined according to the same distribution.

    #include <ROOT-Sim.h>
    #define EVENT 1
    #define TOTAL_NUMBER_OF_EVENTS 1000000
    
    typedef struct _state_type {
            int events_executed;
    } state_type;

    void ProcessEvent(int me, time_type now, int event_type, void *content, int size, void *state) {
           time_type timestamp = (time_type)(now + 10 * Random());
           int receiver = (int)(n_prc_tot * Random());
           switch(event_type) {
                    case INIT:
                            state = (state_type *)malloc(sizeof(state_type));
                            SetState(state);
                            state->events_executed = 0;
                            ScheduleNewEvent(me, timestamp, EVENT, NULL, 0);
                break;
               case EVENT:
                        ScheduleNewEvent(me, timestamp, EVENT, NULL, 0);
                break;
        }
    }
    bool OnGVT(int me, void âˆ—snapshot) {
        if (snapshotâˆ’>events_executed < TOTAL_NUMBER_OF_EVENTS)
                return false;
        return true;
    }


This block of code can be used as a skeleton to develop every simulation model. Remember that, when the `INIT` message is received, content can be cast to `(char **)`, becoming an array of size strings which are all the parameters passed at runtime to the application-level software.