---
published: true
lang: en-US
layout: default
title: "Rust Traits: Defining Character - 09"
description: "Rust traits, episode 09: one registry per sensor family, actuators that register themselves too, and the conclusion of the series."
image: docs/06_programmation/rust/015_traits/assets/img00.webp
parent: "Rust"
#math: mathjax
nav_order: 359
date               : 2025-09-14 14:05:00
last_modified_date : 2026-12-14 19:45:52
---


# {{ page.title }}
{: .no_toc }

{{ page.description }}
{: .lead }


<!-- <h2 align="center">
<span style="color:orange"><b>This post is under construction.</b></span>
</h2> -->

## This is Episode 09
{: .no_toc .fs-5 }

{: .note }
> This post is a series in **3 parts** and **10 episodes**. Like on ski slopes, colors tell the difficulty.
>
> **🟢 Part 1: The Basics.** Enough for everyday Rust. Just starting? Stop at the end of Part 1.
> * [Episode 00]({%link docs/06_programmation/rust/015_traits/traits_00.md%}): Introduction, how the series is organized, a first trait and static dispatch with `impl Trait` and generics.
> * [Episode 01]({%link docs/06_programmation/rust/015_traits/traits_01.md%}): Dynamic dispatch with `Box<dyn Trait>`, default implementations, multiple traits and `where` clauses.
>
> **🔵 Part 2: Trait Patterns**
> * [Episode 02]({%link docs/06_programmation/rust/015_traits/traits_02.md%}): Implementing `Display` on our own types, then blanket implementations.
> * [Episode 03]({%link docs/06_programmation/rust/015_traits/traits_03.md%}): The orphan rules, and the newtype pattern to get around them.
> * [Episode 04]({%link docs/06_programmation/rust/015_traits/traits_04.md%}): Trait bounds inheritance, extension traits, and `Display` for trait objects.
> * [Episode 05]({%link docs/06_programmation/rust/015_traits/traits_05.md%}): Associated types.
> * [Episode 06]({%link docs/06_programmation/rust/015_traits/traits_06.md%}): Associated constants and associated functions.
>
> **🔴 Part 3: From Traits to Plugins**
> * [Episode 07]({%link docs/06_programmation/rust/015_traits/traits_07.md%}): Modules and crates, creating sensors dynamically.
> * [Episode 08]({%link docs/06_programmation/rust/015_traits/traits_08.md%}): Self-registering sensors with `once_cell`.
> * [Episode 09]({%link docs/06_programmation/rust/015_traits/traits_09.md%}) **(you are here)**: One registry per sensor family, sensors and actuators, and the conclusion.



## TL;DR
{: .no_toc }

* Multiple registries can coexist (temperature, pH, etc.) or be unified if needed
* Several references of a sensor, several instances of the same reference: nothing changes in the registry
* Same approach works for **actuators**: register themselves, instantiate on demand, expose [methods]({%link docs/06_programmation/001_computer_science_vocabulary/computer_science_vocabulary.md%}#function-method-procedure) (`get_state`, `set_state`)
* Result: a modular, extensible plugin-like architecture for sensors and actuators

<div align="center">
<img src="./assets/img00.webp" alt="Star Wars style poster May the Trait Be With You, Episode 1 and a half, The Trait Awakens, with a Death Star and a star destroyer" width="450"/><br/>
<!-- <span>In space, no one can hear you scream.</span> -->
</div>


## Table of Contents
{: .no_toc .text-delta}
- TOC
{:toc}


In the [previous episode]({%link docs/06_programmation/rust/015_traits/traits_08.md%}), the sensors registered themselves in a global registry built with `once_cell`. Now we add pH sensors, several references and instances of the same sensor, then actuators.









<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## 🔴 Part 3 (continued): From Traits to Plugins









<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## Once Cell - Different types of sensors

Where we have 2 registries. One for temperature sensors and another for pH sensors.

### Running the demo code
{: .no_toc }

* Right click on `assets/12_once_cell_1`
* Select the option "Open in Integrated Terminal"
* `cargo add rand`
* `cargo add once_cell`
* `cargo run`

<div align="center">
<img src="./assets/img35.webp" alt="Terminal in 12_once_cell_1: cargo run reads three thermocouples, RTD 01, IsFET_01 and Probe_42" width="450" loading="lazy"/><br/>
<!-- <span>Comment about the picture above</span> -->
</div>



### Explanations 1/2
{: .no_toc }

People were so pleased with the previous POC that they ask us a new version :
1. with not only temperature sensors but also, other kinds of sensors : they mentioned pH meter, strain gauges, flow meter...
1. with multiple references under a kind of sensor. The idea is to show that under `sensor/temperature/thermocouple` we can have `termocoupleX`, `termocoupleY`...
1. with multiple instances of the same sensor reference because in a plant you can easily have 100 temperature sensors of the same reference.

No worry. This section is short and easy because we already know all we need to know : traits, hub files, once_cell...

If you know nothing about sensors, below I added pH sensors in a dedicated directory. pH sensors help to measure the acidity of a solution. I added 2 kinds of pH meters : probe and ISFET. The idea is to answer point 1 above.

Below, think about the `ph` directory as a copy/paste/rename of the temperature directory. Nothing more. The hub files, traits and implementation are used exactly the same way.

Note that in the thermocouple directory we now have `thermocouple_128` adn `thermocouple_256`. Two different thermocouple references. This is to answer point 2 above.

See below the file hierarchy of the project.


### Show me the code!
{: .no_toc }

```
.
│   .gitignore
│   Cargo.lock
│   Cargo.toml
│
├───src
│   │   lib.rs
│   │   main.rs
│   │   sensors.rs
│   │
│   └───sensors
│       │   ph.rs
│       │   temperature.rs
│       │
│       ├───ph
│       │   │   isfet.rs
│       │   │   ph_sensor.rs
│       │   │   probe.rs
│       │   │
│       │   ├───isfet
│       │   │       isfet_1024.rs
│       │   │
│       │   └───probe
│       │           probe_2048.rs
│       │
│       └───temperature
│           │   rtd.rs
│           │   temperature_sensor.rs
│           │   thermocouple.rs
│           │
│           ├───rtd
│           │       rtd_512.rs
│           │
│           └───thermocouple
│                   thermocouple_128.rs
│                   thermocouple_256.rs
│
└───target
```


### Explanations 2/2
{: .no_toc }



In `main.rs` we still have the `sensors::register();` function call followed by the creation of :
* `thermo_01` and `thermo_02` to address point 2
* `thermo_02` and `thermo_03` to address point 3
* `isfet_01` and `probe_42` to address point 1

Here is `main.rs` :

```rust
use demo_registry_1::sensors;
use demo_registry_1::sensors::ph::ph_sensor;
use demo_registry_1::sensors::temperature::temperature_sensor;

fn main() {
    sensors::register();

    let thermo_01 = temperature_sensor::make_sensor("Thermocouple_type_128").expect("Unknown sensor");
    let thermo_02 = temperature_sensor::make_sensor("Thermocouple_type_256").expect("Unknown sensor");
    let thermo_03 = temperature_sensor::make_sensor("Thermocouple_type_256").expect("Unknown sensor");

    println!("\nSensors:");
    println!("Thermocouple 01: {:6.2}", thermo_01.get_temp());
    println!("Thermocouple 02: {:6.2}", thermo_02.get_temp());
    println!("Thermocouple 03: {:6.2}", thermo_03.get_temp());

    let rtd_01 = temperature_sensor::make_sensor("Rtd_type_512").expect("Unknown sensor");
    println!("RTD 01         : {:6.2}", rtd_01.get_temp());

    let isfet_01 = ph_sensor::make_sensor("IsFET_type_1024").expect("Unknown sensor");
    println!("IsFET_01       : {:6.2}", isfet_01.get_ph());

    let probe_42 = ph_sensor::make_sensor("Probe_type_2048").expect("Unknown sensor");
    println!("Probe_42       : {:6.2}", probe_42.get_ph());
}
```

You should be able to navigate within the project as we did before.

One thing however. In `src/sensors/temperature/temperature_sensor.rs` we have :

```rust
// temperature_sensor.rs
use once_cell::sync::Lazy;
use std::collections::HashMap;
use std::sync::Mutex;

pub trait TemperatureSensor {
    fn get_temp(&self) -> f64;
}

// Type alias for a constructor function returning a boxed sensor
type Constructor = fn() -> Box<dyn TemperatureSensor>;

// Global registry of sensor constructors
pub static TEMPERATURE_SENSOR_REGISTRY: Lazy<Mutex<HashMap<&'static str, Constructor>>> = Lazy::new(|| Mutex::new(HashMap::new()));

// Called by sensors
pub fn register_sensor(name: &'static str, constructor: Constructor) {
    let mut map = TEMPERATURE_SENSOR_REGISTRY.lock().expect("TEMPERATURE_SENSOR_REGISTRY mutex poisoned");
    map.insert(name, constructor);
}

// Called by binaries (main.rs, examples, tests...) to creates a sensor by name
pub fn make_sensor(name: &str) -> Option<Box<dyn TemperatureSensor>> {
    let map = TEMPERATURE_SENSOR_REGISTRY.lock().expect("TEMPERATURE_SENSOR_REGISTRY mutex poisoned");
    map.get(name).map(|ctor| ctor())
}

```
While in `src/sensors/ph/ph_sensor.rs` we have :

```rust
// ph_sensor.rs
use once_cell::sync::Lazy;
use std::collections::HashMap;
use std::sync::Mutex;

pub trait PhSensor {
    fn get_ph(&self) -> f64;
}

// Type alias for a constructor function returning a boxed sensor
type Constructor = fn() -> Box<dyn PhSensor>;

// Global registry of sensor constructors
pub static PH_SENSOR_REGISTRY: Lazy<Mutex<HashMap<&'static str, Constructor>>> = Lazy::new(|| Mutex::new(HashMap::new()));

// Called by sensors
pub fn register_sensor(name: &'static str, constructor: Constructor) {
    let mut map = PH_SENSOR_REGISTRY.lock().expect("PH_SENSOR_REGISTRY mutex poisoned");
    map.insert(name, constructor);
}

// Called by binaries (main.rs, examples, tests...) to creates a sensor by name
pub fn make_sensor(name: &str) -> Option<Box<dyn PhSensor>> {
    let map = PH_SENSOR_REGISTRY.lock().expect("PH_SENSOR_REGISTRY mutex poisoned");
    map.get(name).map(|ctor| ctor())
}
```

Both used `Mutex` and not `RwLock` but this is not the point. No, the point I want to underline is that one create a static global `TEMPERATURE_SENSOR_REGISTRY` while the other one create `PH_SENSOR_REGISTRY`. This means that the application ends up with 2 registries in memory. This might be smart if we have lot of temperature sensors and pH sensors and if we want to shorten look up time. If the look up time is not an issue we could create a unique `SENSOR_REGISTRY`. Obviously this one should be created in `src/sensors.rs` (the common ancestor of all the sensors).

Other than that, I think we're done.



### Exercise
{: .no_toc }

1. Can you extend the application with weight sensors returning f64 in Newton (mass in kg *9.1)?
    * copy paste pH directory
    * Rename files and hub files
    * Review the trait
    * Don't forget to register
    * Instantiate and make measurements in `main()`
1. This one is **hard** and it takes time
    * Code in `src/sensors/temperature/temperature_sensor.rs` and `src/sensors/ph/ph_sensor.rs` identical. It looks like this :

    ```rust
    // temperature_sensor.rs

    use once_cell::sync::Lazy;
    use std::collections::HashMap;
    use std::sync::Mutex;

    pub trait TemperatureSensor {
        fn get_temp(&self) -> f64;
    }

    // Type alias for a constructor function returning a boxed sensor
    type Constructor = fn() -> Box<dyn TemperatureSensor>;

    // Global registry of sensor constructors
    pub static TEMPERATURE_SENSOR_REGISTRY: Lazy<Mutex<HashMap<&'static str, Constructor>>> = Lazy::new(|| Mutex::new(HashMap::new()));

    // Called by sensors
    pub fn register_sensor(name: &'static str, constructor: Constructor) {
        let mut map = TEMPERATURE_SENSOR_REGISTRY.lock().expect("TEMPERATURE_SENSOR_REGISTRY mutex poisoned");
        map.insert(name, constructor);
    }

    // Called by binaries (main.rs, examples, tests...) to creates a sensor by name
    pub fn make_sensor(name: &str) -> Option<Box<dyn TemperatureSensor>> {
        let map = TEMPERATURE_SENSOR_REGISTRY.lock().expect("TEMPERATURE_SENSOR_REGISTRY mutex poisoned");
        map.get(name).map(|ctor| ctor())
    }
    ```
    * Copy-paste `assets/12_once_cell_1` directory
    * Reorganize the project so that the code of the registries is monomorphized
    * If you did'nt yet, replace `Mutex` with `RwLock`
    * **One solution** :
        * Right click on `assets/12_once_cell_1_bis`
        * Select the option "Open in Integrated Terminal"
        * `cargo run`

<div align="center">
<img src="./assets/img38.webp" alt="Terminal in 12_once_cell_1_bis: the same six sensor readings, thermocouples, RTD, IsFET and Probe_42" width="450" loading="lazy"/><br/>
<!-- <span>Comment about the picture above</span> -->
</div>



### Summary
{: .no_toc }

* The previous file organization is reused for adding **pH sensors** alongside temperature sensors.
* Each sensor family (`temperature`, `ph`) has its **own registry** implemented with `once_cell::Lazy<Mutex<HashMap<...>>>`.
* `main()` registers all sensors, then instantiates them by name via `make_sensor()`.
* Having **two registries** allows faster lookups per family; alternatively, a single unified registry could be used.









<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## Once Cell - Sensors and actuators

Where the application finally uses sensors and actuators.

### Running the demo code
{: .no_toc }

* Right click on `assets/13_once_cell_2`
* Select the option "Open in Integrated Terminal"
* `cargo add rand`
* `cargo add once_cell`
* `cargo run`

<div align="center">
<img src="./assets/img36.webp" alt="Terminal in 13_once_cell_2: sensor readings followed by actuators motor_01 and solenoid_01 going from Stopped to Running" width="450" loading="lazy"/><br/>
<!-- <span>Comment about the picture above</span> -->
</div>



### Explanations 1/2
{: .no_toc }

As you can imagine, people now want to see a POC of the complete application where sensors and actuators are used.

This section should be even shorter because, again, we already know all we need to know : traits, hub files, once_cell, REGISTRY...

For demo purpose I created an actuators directory (stuffs that act on the real world to lock doors, heat, cool, turn on alarms). I only created electrical category of actuators but add to kind of electrical motors : servo motor and solenoid.

Again if you don't know or don't care about sensors and actuators this is OK. Imagine that the application must handle different kinds of file format, different kinds of communication protocols... They are organized in directories, subdirectories and files.

See below the files hierarchy of the project.


### Show me the code!
{: .no_toc }

```
.
│   .gitignore
│   Cargo.lock
│   Cargo.toml
│
├───src
│   │   actuators.rs
│   │   lib.rs
│   │   main.rs
│   │   sensors.rs
│   │
│   ├───actuators
│   │   │   electric.rs
│   │   │
│   │   └───electric
│   │       │   electric_actuator.rs
│   │       │   servo_motor.rs
│   │       │   solenoid.rs
│   │       │
│   │       ├───servo_motor
│   │       │       servo_motor_01.rs
│   │       │
│   │       └───solenoid
│   │               solenoid_101.rs
│   │
│   └───sensors
│       │   ph.rs
│       │   temperature.rs
│       │
│       ├───ph
│       │   │   isfet.rs
│       │   │   ph_sensor.rs
│       │   │   probe.rs
│       │   │
│       │   ├───isfet
│       │   │       isfet_1024.rs
│       │   │
│       │   └───probe
│       │           probe_2048.rs
│       │
│       └───temperature
│           │   rtd.rs
│           │   temperature_sensor.rs
│           │   thermocouple.rs
│           │
│           ├───rtd
│           │       rtd_512.rs
│           │
│           └───thermocouple
│                   thermocouple_128.rs
│                   thermocouple_256.rs
│
└───target
```


### Explanations 2/2
{: .no_toc }

In `main.rs` we still have the `sensors::register();` function call followed by `actuators::register();`. Then, as before, we instantiate the sensors. Finally we instantiate actuators (`motor_01` and `solenoid_01`) with `electric_actuator::make_actuator`. We can act on actuators to turn the on and we can also read their status : this is done with the functions `.get_state()` and `.set_state(true)`. This explain why at the bottom of the terminal we see `motor_01   : Stopped` when it is created then `motor_01   : Running` when it is turned on.

Here is `main.rs` :

```rust
use demo_registry_2::actuators;
use demo_registry_2::actuators::electric::electric_actuator;

use demo_registry_2::sensors;
use demo_registry_2::sensors::ph::ph_sensor;
use demo_registry_2::sensors::temperature::temperature_sensor;

fn main() {
    sensors::register();
    actuators::register();

    let thermo_01 = temperature_sensor::make_sensor("Thermocouple_type_128").expect("Unknown sensor");
    let thermo_02 = temperature_sensor::make_sensor("Thermocouple_type_256").expect("Unknown sensor");

    println!("\nSensors:");
    println!("Thermocouple 01: {:6.2}", thermo_01.get_temp());
    println!("Thermocouple 02: {:6.2}", thermo_02.get_temp());

    let rtd_01 = temperature_sensor::make_sensor("Rtd_type_512").expect("Unknown sensor");
    println!("RTD 01         : {:6.2}", rtd_01.get_temp());

    let isfet_01 = ph_sensor::make_sensor("IsFET_type_1024").expect("Unknown sensor");
    println!("IsFET_01       : {:6.2}", isfet_01.get_ph());

    let probe_42 = ph_sensor::make_sensor("Probe_type_2048").expect("Unknown sensor");
    println!("Probe_42       : {:6.2}", probe_42.get_ph());

    println!("\nActuators:");
    let mut motor_01 = electric_actuator::make_actuator("Servo_Motor_type_01").expect("Unknown sensor");
    println!("motor_01   : {}", if motor_01.get_state() { "Running" } else { "Stopped" });
    motor_01.set_state(true);
    println!("motor_01   : {}", if motor_01.get_state() { "Running" } else { "Stopped" });

    let mut solenoid_01 = electric_actuator::make_actuator("Solenoid_type_101").expect("Unknown sensor");
    println!("solenoid_01: {}", if solenoid_01.get_state() { "Running" } else { "Stopped" });
    solenoid_01.set_state(true);
    println!("solenoid_01: {}", if solenoid_01.get_state() { "Running" } else { "Stopped" });
}
```

You are able to navigate into the project. For example here is the content of `electric_actuator.rs` where we can see that a `ELEC_ACTUATOR_REGISTRY` global registry is created.

```rust
use once_cell::sync::Lazy;
use std::collections::HashMap;
use std::sync::Mutex;

pub trait ElectricActuator {
    fn set_state(&mut self, state: bool);
    fn get_state(&self) -> bool;
}

type Constructor = fn() -> Box<dyn ElectricActuator>;

pub static ELEC_ACTUATOR_REGISTRY: Lazy<Mutex<HashMap<&'static str, Constructor>>> = Lazy::new(|| Mutex::new(HashMap::new()));

pub fn register_actuator(name: &'static str, constructor: Constructor) {
    ELEC_ACTUATOR_REGISTRY.lock().unwrap().insert(name, constructor);
}

pub fn make_actuator(name: &str) -> Option<Box<dyn ElectricActuator>> {
    ELEC_ACTUATOR_REGISTRY.lock().unwrap().get(name).map(|ctor| ctor())
}
```

And here is the content of `servo_motor_01.rs`. Without surprise, we find a `register()` function. More interestingly, an actuator needs to store its `state`. Here in a motor we store a boolean to indicate if the engine is running or not. Below we can see the implementation of the `.set_state()` and `.get_state()` methods.

```rust
// servo_motor_01.rs
use crate::actuators::electric::electric_actuator::{self, ElectricActuator};

pub struct ServoMotor01 {
    state: bool,
}

impl ElectricActuator for ServoMotor01 {
    fn set_state(&mut self, new_state: bool) {
        self.state = new_state;
    }

    fn get_state(&self) -> bool {
        self.state
    }
}

pub fn register() {
    electric_actuator::register_actuator("Servo_Motor_type_01", || Box::new(ServoMotor01 { state: false }));
}
```



### Exercise
{: .no_toc }

1. In the actuators, add a `Heater` category and a `gaz` kind of heater. Name the reference `gaz_3852`. In `main()` create an instance `my_gaz_heater`, set it on and off. Read it status after each new setting.
1. Can you easily modify your heater actuator so that the `.set_state()` expect a `f64` parameter representing the percentage of heat to be used (from 0.0 to 100.0). Modify `.get_state()` so that the returned value represents the current percentage of heat.




### Summary
{: .no_toc }

* The project now includes **actuators** in addition to sensors, organized in their own directory structure.
* Actuators implement a trait (`ElectricActuator`) with `.set_state()` and `.get_state()` methods to control and read their status.
* A global **actuator registry** (`ELEC_ACTUATOR_REGISTRY`) is defined with `once_cell::Lazy`, similar to the sensor registries.
* Each actuator type (e.g., **servo motor**, **solenoid**) registers itself with a name and a constructor.
* In `main()`, sensors and actuators are both registered and then instantiated dynamically via `make_sensor()` / `make_actuator()`.









<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->
<!-- ###################################################################### -->

## Conclusion

We started with two thermocouples and one `Measurable` trait. We end with sensors and actuators that register themselves, and a `main()` function that creates them by name without knowing anything about them. Between the two, the same idea came back again and again: a trait is a contract, and once the contract exists, the compiler works for us.

If we keep only a few reflexes:
* Static dispatch (`impl Trait`, `<T: Trait>`) when the types are known at compile time, dynamic dispatch (`Box<dyn Trait>`) when they are discovered at runtime.
* Default implementations, blanket implementations and extension traits let the compiler write the repetitive code.
* The orphan rules are not an obstacle: a newtype gets us around them.
* Associated types, constants and functions belong to the type, not to the instance.
* Traits, modules and a registry built with `once_cell` are enough to organize an application around plugins.

All the code of the series is in the [GitHub repo](https://github.com/40tude/traits_as_plugins){:target="_blank"}. Now it is our turn: take a project of ours, spot two data types that share some behavior, and extract the trait. This is where the "click" happens.




----

| Previous episode | Next episode |
|:---|---:|
| [← Episode 08: Self-registering sensors]({%link docs/06_programmation/rust/015_traits/traits_08.md%}) | [Back to episode 00: Static dispatch ↺]({%link docs/06_programmation/rust/015_traits/traits_00.md%}) |
