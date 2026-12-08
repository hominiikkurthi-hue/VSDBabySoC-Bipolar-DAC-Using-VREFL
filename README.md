# VSDBabySoC-Bipolar-DAC-Using-VREFL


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

<img width="1633" height="1250" alt="WhatsApp Image 2026-12-06 at 1 26 33 PM" src="https://github.com/user-attachments/assets/d786e0a3-c8d7-4345-84f6-370f10803985" />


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

<img width="959" height="532" alt="taskwaveform1" src="https://github.com/user-attachments/assets/8253118f-583a-4b29-b3f2-e37cf17a9ea1" />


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
avsddac dac (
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
|---|---|
| DAC resolution | 10 bits |
| VREFH | +1.65 V |
| VREFL | -1.65 V |
| Minimum digital code | 0 |
| Maximum DAC code | 1023 |
| Maximum code sent by this program | 946 |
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

### 6.7 Maximum Output Voltage

**DAC theoretical maximum (D = 1023):**

OUT = -1.65 + (1023 / 1023) × 3.3

OUT = **+1.65 V**

**Maximum reached by this program (D = 946):**

The processor never sends code 1023. The register r17 peaks at 946, so the highest code reaching the DAC is D = 946.

OUT = -1.65 + (946 / 1023) × 3.3

OUT = -1.65 + 3.0516

OUT ≈ **+1.4016 V (about +1.40 V)**

So the real maximum output of this simulation is about +1.40 V. The +1.65 V value is only the DAC's theoretical limit if code 1023 were applied.

### 6.8 Digital Codes Closest to 0 V

The two middle codes are 511 and 512.

For D = 511:

OUT = -1.65 + (511 / 1023) × 3.3

OUT ≈ **-1.6129 mV**

For D = 512:

OUT = -1.65 + (512 / 1023) × 3.3

OUT ≈ **+1.6129 mV**

Both codes are equally close to zero.

### 6.9 Calculation Summary

| Parameter | Calculated Value |
|---|---:|
| Number of levels | 1024 |
| Digital input range | 0–1023 |
| Reference voltage range | 3.3 V |
| LSB size | 3.2258 mV |
| Minimum theoretical output (D = 0) | -1.65 V |
| Maximum theoretical output (D = 1023) | +1.65 V |
| Maximum output reached by this program (D = 946) | +1.4016 V (≈ +1.40 V) |
| Output at code 511 | -1.6129 mV |
| Output at code 512 | +1.6129 mV |

### Handwritten Calculations

The following images show the calculations I performed before running the modified simulation.

<img width="982" height="1600" alt="image" src="https://github.com/user-attachments/assets/12b4fa09-099b-4f30-8878-b3db23616fb5" />


<img width="982" height="1601" alt="image" src="https://github.com/user-attachments/assets/d0e0b0dc-3529-43a1-885e-a616afa2715b" />

<img width="988" height="1601" alt="image" src="https://github.com/user-attachments/assets/7ce979f2-8763-4043-8ebb-3ef651ffdc7f" />



## 7. Step 4 – Think and Answer

### Q1. In the original design, VREFL is left unconnected. What value does the DAC actually see?

I checked `uut.dac.VREFL` in the original design using GTKWave. Its value is **0 V**.

<img width="959" height="529" alt="image" src="https://github.com/user-attachments/assets/6f42b8dd-1c15-4250-bf58-b73556c94bb6" />


So the original DAC used VREFL = 0 V. Its output was unipolar (0 V to 3.3V).

this is only how the simulator works. On real hardware, an unconnected analog pin is not automatically 0 V. It would be floating.

### Q2. Is this offset-binary coding?

Yes. The DAC uses an unsigned 10-bit digital input and maps the input codes across the negative and positive reference voltages.

Some important codes are:

| Digital Code | Expected Output |
|---|---|
| 0 | -1.65 V |
| 511 | -1.6129 mV |
| 512 | +1.6129 mV |
| 946 (program maximum) | +1.4016 V |
| 1023 (DAC maximum) | +1.65 V |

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

<img width="959" height="538" alt="taskwaveform2" src="https://github.com/user-attachments/assets/0e3b0d50-e18f-47ac-ab64-ab19a8e1dba5" />

<img width="957" height="536" alt="taskwave3" src="https://github.com/user-attachments/assets/38af20bf-d789-46cc-84a0-fa841b6f3f89" />

<img width="959" height="523" alt="image" src="https://github.com/user-attachments/assets/64897e9c-87d6-4428-8da1-6e6dd75d21b7" />


### 8.4 Simulation Log

The simulation completed with the following terminal output:

```text
VCD info: dumpfile pre_synth_sim.vcd opened for output.
src/module/testbench.v:63: $finish called at 84999000 (1ps)
```
<img width="959" height="539" alt="image" src="https://github.com/user-attachments/assets/63219f29-490d-4974-bf65-3102cc47d066" />

**VREFH Value in the Original Simulation**

<img width="955" height="533" alt="image" src="https://github.com/user-attachments/assets/04dbb2aa-81ba-497b-b3b8-3f61be5d98df" />



## 9. Prediction vs Simulation

For the codes this program actually sends, the DAC output should vary from about -1.65 V up to about +1.40 V (code 946). It does not reach +1.65 V, because code 1023 is never applied.

The theoretical output is calculated using:

OUT = -1.65 + (D / 1023) × 3.3

During the simulation, the processor output reaches a maximum digital code of 946.

Therefore, the maximum output expected from the observed processor data is approximately +1.40 V, rather than +1.65 V.

To complete the comparison, the analog output must be read from GTKWave at specific digital input codes.


DAC Equation:

`OUT = -1.65 + (D / 1023) × 3.3`

| Digital Input (Hex) | Digital Input (Decimal) | Predicted Output (V) | Measured Output (V) |
|:---:|---:|---:|---:|
| 000 | 0 | -1.6500 | -1.6500 |
| 00F | 15 | -1.6016 | -1.6016 |
| 0BE | 190 | -1.0370 | -1.0371 |
| 3B2 | 946 | +1.4006 | +1.4016 |

The theoretical values and measured values can then be compared to check whether the DAC output follows the expected equation.

**Observation:**

As the digital input increases, the DAC output voltage also increases. The maximum processor output observed in this simulation is limited by the maximum digital code generated by the processor.

## 10. VREFH Connection Check

In the original VSDBabySoC design, the `VREFH` signal was declared as a 1-bit wire. However, the testbench drives the reference voltage as 3.3 V.

A 1-bit wire cannot represent an analog voltage of 3.3 V directly. It can only represent a digital logic value (0 or 1).

To understand what value actually reaches the DAC, I checked the internal signal `uut.dac.VREFH` in the original simulation.

The internal signal was checked using the following hierarchy:

```verilog
uut.dac.VREFH
```

This check helps to identify how the reference voltage is passed from the top-level module to the DAC.

**Observation:**

- Declared signal in the original design: 1-bit wire.
- Reference voltage driven by the testbench: 3.3 V.
- Actual value received by the DAC: 1V.

This shows why the reference voltage declaration and connection must be checked carefully when working with analog signals in Verilog.

In the modified design, the reference voltage ports are declared as `real` so that the DAC can receive the intended analog reference values.

## 11. Conclusion

In this task, I worked on the Bipolar DAC implementation in the VSDBabySoC project.

Initially, I ran the original simulation and checked the existing DAC behaviour. I then restored the commented-out `VREFL` connection and connected both reference voltages to the DAC.

I calculated the theoretical output voltage for the 10-bit DAC. The reference voltage range is 3.3 V, and the LSB size is approximately 3.2258 mV. The theoretical output range is -1.65 V to +1.65 V.

During the processor simulation, the maximum digital input observed was 946. Therefore, the corresponding maximum expected output is approximately +1.40 V.

Finally, I ran the modified simulation and observed the waveforms using GTKWave. This task helped me understand how the upper and lower reference voltages affect DAC output and how digital input codes are converted into analog voltages.

## 12. References

1. [VSDBabySoC – GitHub Repository](https://github.com/manili/VSDBabySoC)
2. [SFAL VSD SoC Journey – VSDBabySoC Project](https://github.com/hemanthkumardm/SFAL-VSD-SoC-Journey/tree/main/12.%20VSDBabySoC%20Project)
3. [Icarus Verilog](https://github.com/steveicarus/iverilog)
4. [GTKWave](https://gtkwave.sourceforge.net/)

---

**Project:** Bipolar DAC Using VREFL  
**Platform:** VSDBabySoC  
**Simulation:** Icarus Verilog  
**Waveform Viewer:** GTKWave
