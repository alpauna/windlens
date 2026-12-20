# Wiring

## Power path
```
HEAD                                                  MAST BASE
generator --3 phase--+---------- 3 x 10 AWG --------> wind charge controller --fuse--> 12 V battery
                     |                                       |
              2 NC relays short A-B, B-C                 dump load (metal, clear of anything that burns)
              (coil powered = rotor free)

head electronics <---- 2 x 14 AWG <---- E-stop (NC) <---- 10 A fuse <---- battery
```
- Use a **wind** controller with a dump load. A solar controller can disconnect the turbine and let it run away.
- Put fuses at the battery. Never fuse or switch the three generator wires: opening them unloads the rotor.
- Rate dump load and controller for at least 200 W, and the relay contacts above the generator's short-circuit current. Check with the maker that the generator tolerates shorting.
- Pressing E-stop cuts head power: gate drops, rotor shorts, pin engages.
- Use fine-strand flexible cable through the mast, hung from a strain relief with a loop at the bottom.

## ESP32 pins
The S3 column is for the Freenove ESP32-S3 WROOM with no camera fitted. The other is for a classic ESP32, WROOM or WROVER.

| S3 GPIO | ESP32 GPIO | Signal | Notes |
|---|---|---|---|
| 4 | 19 | Yaw motor PWM | PWM+DIR driver, 10 A or more |
| 5 | 14 | Yaw motor DIR |  |
| 6 | 18 | Winch PWM | same driver type |
| 7 | 5 | Winch DIR | high = pay out |
| 15 | 23 | Gate latch magnet | logic-level MOSFET + flyback diode |
| 16 | 13 | Mast pin solenoid | MOSFET + flyback. Powered = retracted |
| 17 | 4 | Brake relay coils | MOSFET + flyback. Powered = rotor free |
| 18 | 27 | Rotor hall sensor | open collector, 3.3 V pull-up, 2 magnets |
| 8 | 26 | Anemometer | reed or open collector |
| 9 | 32 | Yaw limit + | **normally closed** to ground; opens at +300° |
| 10 | 33 | Yaw limit - | same, at -300° |
| 11 | 25 | Pin retracted | closes to ground when fully out |
| 12 | 34 | Gate latched open | closes to ground, 10k pull-up to 3.3 V |
| 13 | 35 | Gate fully shut | same |
| 14 | 36 | Winch cord fully paid out | same |
| 21 | 39 | Fault reset button | same |
| 1 | 21 | I2C SDA | 3.3 V, short leads |
| 2 | 22 | I2C SCL | same |

Fit a 10k pulldown at the driver on every output except the two DIR pins. Use a 12 V to 5 V buck with a surge clamp on its input.

## I2C
- **AS5600** (0x36): wind vane. It must turn freely through 360°.
- **ADS1115** (0x48, 3.3 V): A0 = yaw pot wiper with 100k to ground, A1 = pot supply (3.3 V), A2 = battery through 100k / 10k.

## Base station (second ESP32, in a box at the mast base)
```
wind controller BATT+ ---- 50 A / 75 mV shunt ---- fuse ---- battery +
                             |            |
                           IN+          IN-      INA226 (VBUS to the battery side, GND to battery -)
```
- INA226 I2C: SDA/SCL on GPIO **8/9** (S3) or **21/22** (classic). Power it from 3.3 V.
- **Most INA226 breakout boards carry their own small shunt, marked R100. Remove it**, or it will sit across the big shunt and spoil the reading.
- Put a 1 A fuse in each sense wire at the shunt. These wires are tied straight to the battery.
- Connect every load, the head included, on the **battery** side of the shunt. Then it reads only what the turbine delivers. Power burned in the dump load does not show.
- Negative watts while charging means IN+ and IN- are swapped. Trim `SHUNT_OHMS` in `src/base/main.cpp` against a clamp meter.
- Feed the ESP32 from the battery through a 1 A fuse and a 12 V to 5 V buck. Size both bucks for 1 A: Wi-Fi draws short bursts.

## Fault codes (serial, 115200)
1 overspeed, 2 gate, 3 battery, 4 rpm sensor, 5 wind sensor, 6 yaw sensor, 7 vane, 8 yaw limit, 9 yaw stalled, 10 yaw reversed, 11 mast pin.
States: 0 shut, 1 opening, 2 paying out cord, 3 calm, 4 running, 5 closing, 6 fault.
