# VSDBabySoC-Bipolar-DAC-Using-VREFL
# TASK 07 – Bipolar DAC Using VREFL

## Project Details

- **Project Name:** VSDBabySoC
- **Task:** Bipolar DAC Using VREFL
- **DAC Module:** `avsddac`
- **DAC Resolution:** 10-bit
- **Tools Used:** Icarus Verilog, GTKWave, Ubuntu Linux, Git and GitHub

---

## 1. Introduction

A Digital-to-Analog Converter (DAC) converts digital data into an analog voltage.

In the VSDBabySoC project, the `avsddac` module is used to convert the 10-bit digital output from the RISC-V processor into an analog voltage.

While checking the original design, I found that the `VREFL` connection was commented out. Because of this, the DAC was not receiving the lower reference voltage through the top-level module.

In this task, I restored the `VREFL` connection and connected it to the DAC. I used the following reference voltages:

- **VREFH = +1.65 V**
- **VREFL = -1.65 V**

With these values, the DAC can produce both positive and negative output voltages.

I first ran the original simulation to understand the existing design. Then I made the required changes, performed the calculations and ran the simulation again. Finally, I checked the output waveforms using GTKWave.

## 2. Objectives

The main objectives of this task are:

- Understand how the DAC works in the VSDBabySoC project.
- Run the original pre-synthesis simulation.
- Restore the commented-out `VREFL` connection.
- Connect the upper and lower reference voltages to the DAC.
- Calculate the expected DAC output voltage.
- Observe the digital input and analog output in GTKWave.
- Compare theoretical calculations with simulation results.
- Understand offset-binary and two's-complement coding.

## 3. Block Diagram

The following diagram shows the main connections between the modules used in the VSDBabySoC project.

![VSDBabySoC Block Diagram](https://github.com/user-attachments/assets/d2daa71b-e9cc-4e34-bb24-65a609234a5a)

### Block Diagram Explanation

1. The testbench provides the input signals and reference voltages.
2. The `avsdpll` module generates the clock signal.
3. The `rvmyth` processor generates the 10-bit digital output `RV_TO_DAC[9:0]`.
4. The `avsddac` module receives the digital input and reference voltages.
5. The DAC converts the digital input into the analog output `OUT`.

## 4. Step 1 – Original Simulation

Before changing the design, I ran the original pre-synthesis simulation.

### Tools Used

- Icarus Verilog for simulation.
- GTKWave for viewing waveforms.
- Ubuntu Linux for running the commands.

### Commands

```bash
cd ~/TASK/VSDBabySoC
source ~/vsdbabysoc_env/bin/activate
make pre_synth_sim
```

To open the waveform:

```bash
gtkwave output/pre_synth_sim/pre_synth_sim.vcd
```

### Signals Observed

| Signal | Description |
|---|---|
| `REF` | Reference clock input |
| `CLK` | PLL-generated clock |
| `reset` | Processor reset |
| `RV_TO_DAC[9:0]` | Digital input to the DAC |
| `OUT` | Analog DAC output |

### Original Simulation Waveform

![Original Simulation Waveform](https://github.com/user-attachments/assets/ddba00cb-a53c-449c-9376-876ce5d7a554)

**Observation:**

I ran the original simulation to understand how the processor output was connected to the DAC. I used this waveform as a reference before making changes to the design.

## 5. Step 2 – Restoring the VREFL Connection

### 5.1 Changes in avsddac.v

The DAC module receives four signals:

- `OUT` – Analog output.
- `D` – 10-bit digital input.
- `VREFH` – Upper reference voltage.
- `VREFL` – Lower reference voltage.

The DAC output is calculated using the following equation:

```verilog
OUT_reg = VREFL +
          ($itor(Dext) / 1023.0) *
          (VREFH - VREFL);
```

The lower reference voltage is included in the calculation so that the output can extend into the negative voltage range.

### 5.2 Changes in vsdbabysoc.v

I restored the `VREFL` input in the top-level module and connected it to the DAC instance.

```verilog
avsddac avsddac (
    .OUT(OUT),
    .D(RV_TO_DAC),
    .VREFH(VREFH),
    .VREFL(VREFL)
);
```

### 5.3 Changes in testbench.v

I declared the reference voltage signals in the testbench.

```verilog
reg real VREFL;
reg real VREFH;
wire real OUT;
```

The reference voltages were initialized as follows:

```verilog
VREFH = 1.65;
VREFL = -1.65;
```

Both reference voltage signals were connected to the top-level module.

After making these changes, I ran the simulation again.

## 6. Step 3 – Theoretical Calculations

Before checking the modified waveform, I calculated the expected DAC output values.

### 6.1 Given Specifications

| Parameter | Value |
|---|---:|
| DAC resolution | 10 bits |
| VREFH | +1.65 V |
| VREFL | -1.65 V |
| Minimum digital code | 0 |
| Maximum digital code | 1023 |
| Reference voltage range | 3.3 V |

### 6.2 Number of Digital Levels

Formula:

Number of levels = 2^N

For a 10-bit DAC:

2^10 = 1024

Therefore, the DAC has 1024 possible digital input codes, ranging from 0 to 1023.

### 6.3 Reference Voltage Range

Formula:

Reference range = VREFH - VREFL

Substituting the values:

= 1.65 - (-1.65)

= 1.65 + 1.65

= **3.3 V**

### 6.4 DAC Output Equation

The output voltage is calculated using:

OUT = VREFL + [D / (2^N - 1)] × (VREFH - VREFL)

For a 10-bit DAC:

OUT = -1.65 + (D / 1023) × 3.3

Where:

- OUT = Analog output voltage
- D = Digital input value
- N = Number of DAC bits
- VREFH = Upper reference voltage
- VREFL = Lower reference voltage

### 6.5 LSB Calculation

LSB is the voltage difference between two consecutive digital codes.

Formula:

LSB = (VREFH - VREFL) / (2^N - 1)

= 3.3 / 1023

= 0.0032258 V

= **3.2258 mV**

### 6.6 Minimum Output Voltage

At digital input D = 0:

OUT = -1.65 + (0 / 1023) × 3.3

OUT = **-1.65 V**

### 6.7 Maximum Theoretical Output Voltage

At digital input D = 1023:

OUT = -1.65 + (1023 / 1023) × 3.3

OUT = **+1.65 V**

This is the theoretical full-scale output of the DAC.

However, during the processor simulation, the maximum digital code observed was 946. Therefore, the processor does not reach the full-scale code of 1023 in the observed simulation.

### 6.8 Maximum Output Reached by the Processor

The maximum observed digital input is:

D = 946

Using the DAC equation:

OUT = -1.65 + (946 / 1023) × 3.3

OUT = -1.65 + 3.0516

OUT ≈ **+1.40 V**

Therefore, the maximum output corresponding to the observed processor code is approximately +1.40 V.

### 6.9 Digital Codes Closest to 0 V

The two middle codes are 511 and 512.

For D = 511:

OUT = -1.65 + (511 / 1023) × 3.3

OUT ≈ **-1.6129 mV**

For D = 512:

OUT = -1.65 + (512 / 1023) × 3.3

OUT ≈ **+1.6129 mV**

Both codes are equally close to zero.

### 6.10 Calculation Summary

| Parameter | Calculated Value |
|---|---:|
| Number of levels | 1024 |
| Digital input range | 0–1023 |
| Reference voltage range | 3.3 V |
| LSB size | 3.2258 mV |
| Minimum theoretical output | -1.65 V |
| Maximum theoretical output | +1.65 V |
| Maximum observed processor code | 946 |
| Output at code 946 | Approximately +1.40 V |
| Output at code 511 | -1.6129 mV |
| Output at code 512 | +1.6129 mV |

### Handwritten Calculations

The following images show the calculations I performed before running the modified simulation.

![Calculation 1](https://github.com/user-attachments/assets/41ad9c3b-fa57-48b6-88c2-11cb1eb63ea7)

![Calculation 2](https://github.com/user-attachments/assets/e0c5bc3f-f615-43a4-9a63-daf1eff38f51)

![Calculation 3](https://github.com/user-attachments/assets/936d7a30-3ccf-4d11-9748-11b2a282d295)

![Calculation 4](https://github.com/user-attachments/assets/52d70054-c011-4fa5-81d3-2cef6b8d05ff)

## 7. Step 4 – Think and Answer

### Q1. In the original design, VREFL is left unconnected. What value does the DAC actually see?

In the original design, the `VREFL` connection is not connected at the top level.

To find the actual value received by the DAC, I need to check the internal signal:

```verilog
uut.dac.VREFL
```

The value must be observed in the original simulation rather than assuming that it is automatically zero.

**Original simulation result:**

- Value of `uut.dac.VREFL`: [Enter the actual value observed in GTKWave or the simulator]

If the DAC receives 0 V, its output range will depend on the upper reference voltage and will be unipolar.

An unconnected physical analog input should not be assumed to be grounded.

### Q2. Is this offset-binary coding?

Yes. The DAC uses an unsigned 10-bit digital input and maps the input codes across the negative and positive reference voltages.

Some important codes are:

| Digital Code | Expected Output |
|---|---:|
| 0 | -1.65 V |
| 511 | -1.6129 mV |
| 512 | +1.6129 mV |
| 1023 | +1.65 V |

This is an offset-binary style mapping because the middle digital codes represent voltages close to zero.

### Q3. How would you get two's-complement behaviour?

For two's-complement operation, the digital input must be treated as a signed 10-bit number.

The signed range is:

- Minimum value = -512
- Maximum value = +511

The signed output equation can be written as:

OUT = (S / 512) × 1.65

Where S represents the signed decimal value of the input.

| 10-bit Input | Signed Decimal Value |
|---|---:|
| `1000000000` | -512 |
| `1111111111` | -1 |
| `0000000000` | 0 |
| `0000000001` | +1 |
| `0111111111` | +511 |

The Verilog code must convert the input into a signed value before calculating the output.

## 8. Step 5 – Modified Simulation

After restoring the `VREFL` connection, I ran the pre-synthesis simulation again.

### 8.1 Simulation Commands

```bash
cd ~/TASK/VSDBabySoC
source ~/vsdbabysoc_env/bin/activate
make pre_synth_sim
```

To open the generated waveform:

```bash
gtkwave output/pre_synth_sim/pre_synth_sim.vcd
```

### 8.2 Simulation Inputs

The reference voltages used in the modified simulation are:

```verilog
VREFH = 1.65;
VREFL = -1.65;
```

The processor generates the digital input `RV_TO_DAC[9:0]`, which is connected to the DAC.

### 8.3 Signals Observed in GTKWave

The following signals were checked:

- `REF`
- `CLK`
- `reset`
- `RV_TO_DAC[9:0]`
- `VREFH`
- `VREFL`
- `OUT`

### Modified Simulation Waveform

![Modified DAC Simulation](https://github.com/user-attachments/assets/d49c5b71-bc51-47c3-a3ec-ffc5ecff46a1)

### 8.4 Simulation Log

The simulation completed with the following terminal output:

```text
VCD info: dumpfile pre_synth_sim.vcd opened for output.
src/module/testbench.v:63: $finish called at 84999000 (1ps)
```

![Simulation Log](https://github.com/user-attachments/assets/c6d55536-ec19-4cfa-8d3e-127e700a924f)

### Additional Waveform Observation

![Additional Simulation Waveform](https://github.com/user-attachments/assets/3f52cc28-2c4e-4f98-9f95-527682b3542a)

## 9. Prediction vs Simulation

The theoretical output is calculated using:

OUT = -1.65 + (D / 1023) × 3.3

During the simulation, the processor output reaches a maximum digital code of 946.

Therefore, the maximum output expected from the observed processor data is approximately +1.40 V, rather than +1.65 V.

To complete the comparison, the analog output must be read from GTKWave at specific digital input codes.

| Digital Input | Predicted Output | Measured Output |
|---:|---:|---:|
| 511 | -1.6129 mV | [Enter GTKWave value] |
| 512 | +1.6129 mV | [Enter GTKWave value] |
| 946 | +1.4006 V | [Enter GTKWave value] |

The measured values should be entered after checking the corresponding signals in GTKWave.

The theoretical values and measured values can then be compared to check whether the DAC output follows the expected equation.

**Observation:**

As the digital input increases, the DAC output voltage also increases. The maximum processor output observed in this simulation is limited by the maximum digital code generated by the processor.

## 10. VREFH Connection Check

In the original design, the `VREFH` signal was declared as a 1-bit wire.

A 1-bit wire cannot directly represent an analog voltage of 3.3 V. It can only represent a digital logic value.

Therefore, it is important to check what value actually reaches the DAC.

The internal signal to inspect is:

```verilog
uut.dac.VREFH
```

The original simulation waveform should be used to confirm the value.

**Observed VREFH value:** [Enter the actual value from the original simulation]

This check helps identify whether the original reference voltage connection is working as expected.

## 11. Files Included in This Repository

The repository contains the project source files, calculations and simulation evidence.

```text
VSDBabySoC-Bipolar-DAC-Using-VREFL/
│
├── README.md
│
├── src/
│   ├── module/
│   │   ├── avsddac.v
│   │   ├── vsdbabysoc.v
│   │   ├── testbench.v
│   │   └── other original source files
│   │
│   ├── include/
│   │   └── original include files
│   │
│   └── other original project files
│
├── calculations/
│   └── theoretical_calculations.jpg
│
├── block_diagram/
│   └── block_diagram.jpg
│
├── simulation/
│   ├── baseline_waveform.png
│   ├── modified_waveform.png
│   ├── simulation_log.png
│   └── additional_waveform.png
│
└── Makefile
```

All the required original project files and dependencies should be included so that the simulation can be run again without missing files.

## 12. Conclusion

In this task, I worked on the Bipolar DAC implementation in the VSDBabySoC project.

Initially, I ran the original simulation and checked the existing DAC behaviour. I then restored the commented-out `VREFL` connection and connected both reference voltages to the DAC.

I calculated the theoretical output voltage for the 10-bit DAC. The reference voltage range is 3.3 V, and the LSB size is approximately 3.2258 mV. The theoretical output range is -1.65 V to +1.65 V.

During the processor simulation, the maximum digital input observed was 946. Therefore, the corresponding maximum expected output is approximately +1.40 V.

Finally, I ran the modified simulation and observed the waveforms using GTKWave. This task helped me understand how the upper and lower reference voltages affect DAC output and how digital input codes are converted into analog voltages.

## 13. References

1. [VSDBabySoC – GitHub Repository](https://github.com/manili/VSDBabySoC)
2. [SFAL VSD SoC Journey – VSDBabySoC Project](https://github.com/hemanthkumardm/SFAL-VSD-SoC-Journey/tree/main/12.%20VSDBabySoC%20Project)
3. [Icarus Verilog](https://github.com/steveicarus/iverilog)
4. [GTKWave](https://gtkwave.sourceforge.net/)

---

**Project:** Bipolar DAC Using VREFL  
**Platform:** VSDBabySoC  
**Simulation:** Icarus Verilog  
**Waveform Viewer:** GTKWave
