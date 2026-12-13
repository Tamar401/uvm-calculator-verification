# UVM Calculator Verification

A complete **UVM 1.2** verification environment for a 32-bit calculator DUT (add, subtract, multiply, divide), written in SystemVerilog and simulated with **Synopsys VCS**.

**Result:** 236 transactions checked · 0 errors · **100% functional coverage** · `*** TEST PASSED ***`

▶️ Run it online: [EDA Playground](https://edaplayground.com/x/r_Rb)

## Architecture

```
            +---------------------------- calc_env ----------------------------+
            |  +-------------------- calc_agent --------------------+          |
 sequences --> |  sequencer --> driver ----------+                  |          |
            |  |                                 v                  |          |
            |  |                         calc_if (+ SVA) <--> DUT   |          |
            |  |                          |            |            |          |
            |  |                   in_monitor     out_monitor       |          |
            |  +--------------------------|------------|------------+          |
            |                             |            |                       |
            |             expected (model)|            |actual                 |
            |                             v            v                       |
            |                         +--- scoreboard ---+     coverage        |
            +------------------------------------------------------------------+
```

- **Input monitor** samples the operation that entered the DUT (the randomized stimulus).
- **Output monitor** samples only the DUT result.
- **Scoreboard** computes the *expected* result from the input transaction with a reference model, then compares it in order with the *actual* result (two `uvm_analysis_imp`s).
- **Coverage** (`uvm_subscriber`): operations × operand classes (zero, one, small, large, max), subtraction underflow and division by zero.
- **Assertions (SVA)** in the interface: no X/Z on inputs or result, division by zero returns 0, plus a cover property.

## Stimulus

| Sequence | Purpose |
|---|---|
| `calc_rand_seq` | 200 constrained-random operations with a distribution that reaches 0, 1 and 0xFFFFFFFF |
| `calc_corner_seq` | Directed corner cases: every operation × every operand class, add/multiply overflow, negative subtraction (→ 0), divide by zero (→ 0) |

Soft constraints keep the random traffic legal; the corner sequence overrides them with inline constraints.

## Files

| File | Description |
|---|---|
| `design.sv` | Calculator DUT |
| `testbench.sv` | Top module: clock, reset, interface, DUT, `run_test` |
| `calc_pkg.sv` | Shared types (`oper_e`) |
| `calc_if.sv` | Interface + SVA |
| `calc_seq_item.sv` | Transaction and constraints |
| `calc_sequence.sv` | Random and corner-case sequences |
| `calc_sequencer.sv` / `calc_driver.sv` | Stimulus path |
| `calc_monitor.sv` | Input and output monitors |
| `calc_scoreboard.sv` | Reference model + expected/actual comparison |
| `calc_coverage.sv` | Functional coverage |
| `calc_agent.sv` / `calc_env.sv` | Agent and environment |
| `calc_base_test.sv` / `calc_test.sv` | Tests |

## Running

On EDA Playground: select **UVM 1.2** and **Synopsys VCS**, then click *Run*.

With VCS locally:

```bash
vcs -sverilog -full64 -ntb_opts uvm-1.2 -timescale=1ns/1ns design.sv testbench.sv && ./simv
```

The scoreboard was also validated with an injected DUT bug (it reported the mismatches and `TEST FAILED`).

---
Tamar Yagelnik · Software Engineering (MAHAT), Chip Development & Hardware Verification
