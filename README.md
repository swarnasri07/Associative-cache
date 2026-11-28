# 4-Way Set-Associative Write-Back Cache

A Verilog implementation of a **32 KB, 4-way set-associative cache** controller and datapath using a **write-back, write-allocate** policy and **FIFO** replacement, paired with a behavioral block-RAM main memory module for RTL simulation.

## Key Cache Characteristics

- **Write-Back Policy:** CPU write hits update only the cache line (`data_mem`) and assert its `dirty` bit (`storage_write_dirty = 1'b1`), avoiding immediate main memory writes. Main memory is updated only when a dirty victim block is evicted on a cache miss (`victim_dirty == 1`).
- **Write-Allocate (Fetch-on-Write):** On a write miss, the cache first fetches the missing 128-bit block from main memory (`mem_read`), merges the new 32-bit word via `write_update`, writes the modified block into the cache during `refill`, and marks the line `dirty = 1`.
- **4-Way Set Associativity & FIFO Replacement:** 512 sets with 4 ways per set (2,048 total cache lines). Each set maintains a dedicated 2-bit modulo-4 FIFO counter (`fifo`) that advances upon every line refill.
- **Dirty-Eviction Write-Back Path:** Before refilling a set on a miss, `cache_str` checks `valid[set_index][victim_way] && dirty[set_index][victim_way]`. If dirty, the FSM enters the `write` state to flush `victim_data` back to `{victim_tag, req_index, 2'b00}` before fetching the requested block.

---

## Architecture & Specifications

| Parameter | Specification |
| :--- | :--- |
| **Associativity** | 4-way set-associative |
| **Number of Sets** | 512 (`[0:511]`) |
| **Cache Line Size** | 128 bits (16 bytes / four 32-bit words) |
| **Total Cache Capacity** | 32 KB (`512 sets × 4 ways × 16 bytes`) |
| **Address Width** | 32-bit word-addressed (`[31:0]`) |
| **Write Policy** | **Write-back with write-allocate** (`valid` and `dirty` bits tracked per line) |
| **Replacement Policy** | Per-set 2-bit FIFO counter (`fifo`) |
| **Main Memory** | 64 KB (`4096 × 128-bit` blocks, indexed by `mem_address[13:2]`) |

### 32-Bit Address Breakdown

`address_decoder` splits `cpu_address` into three fields:

```text
 31                 11 10         2 1      0
+---------------------+------------+--------+
|     Tag (21b)       | Index (9b) | Off(2b)|
+---------------------+------------+--------+
```

- **Tag (`addr[31:11]`):** 21-bit tag checked in parallel across all 4 ways.
- **Index (`addr[10:2]`):** 9-bit set index selecting one of the 512 cache sets.
- **Offset (`addr[1:0]`):** 2-bit word offset selecting one of the four 32-bit words in a 128-bit cache line.

---

## Repository Files & Module Overview

- **`code.v`**: Complete single-file Verilog implementation containing `top` and all submodules. *(Note: `top.v` is an earlier draft; use `code.v` or the individual `.v` files below.)*
- **`addr_decoder.v` (`address_decoder`)**: Combinational splitter extracting `tag`, `index`, and `offset` from `cpu_address`.
- **`storage.v` (`cache_str`)**: Stores `data_mem`, `tag_mem`, `valid`, and `dirty` arrays for 512 sets × 4 ways (`(* ram_style = "block" *)`). Reads all 4 ways and victim line status combinationally; writes updates synchronously on `clk`.
- **`comparator.v` (`comparator`)**: Checks `valid[i] && (tag[i] == cpu_tag)` across ways `0`–`3` in parallel and outputs `hit` and `hit_way`.
- **`block_selector.v` (`way_selector`)**: 4-to-1 mux selecting the matching 128-bit `cache_line` from `hit_way`.
- **`word_selecter.v` (`word_selector`)**: 4-to-1 mux extracting the requested 32-bit word (`cpu_read_data`) from `cache_line` via `offset`.
- **`write_update` (in `code.v`)**: Read-modify-write block updater. Overwrites the target 32-bit word slice in `cache_line` (on a write hit) or `mem_data` (on a write miss) with `req_cpu_data`.
- **`fifo.v` (`fifo`)**: Maintains a 2-bit replacement pointer (`status[0:511]`) per set and increments it when `fifo_update` pulses during `refill`.
- **`cntrl.v` (`controller`)**: 5-state FSM managing CPU handshaking (`cpu_ready`), cache writes, dirty victim write-backs, and memory refills.
- **`main_mem.v` (`memory`)**: Behavioral main memory (`4096 × 128-bit` entries) with single-cycle registered read/write responses and a `mem_done` flag.

---

## Controller FSM Flow

1. **`idle` (`3'd0`)**: Asserts `cpu_ready = 1`. When `cpu_read` or `cpu_write` goes high, latches the request (`req_address`, `req_tag`, `req_index`, `req_cpu_data`, `req_read`, `req_write`) and moves to `check`.
2. **`check` (`3'd1`)**:
   - **Read Hit:** Keeps `cpu_ready = 1` and returns to `idle`.
   - **Write Hit:** Writes `updated_block` into `hit_way`, sets `dirty = 1`, asserts `cpu_ready = 1`, and returns to `idle`.
   - **Miss + Clean Victim (`!victim_dirty`):** Deasserts `cpu_ready` and jumps to `mem_read`.
   - **Miss + Dirty Victim (`victim_dirty`):** Deasserts `cpu_ready` and jumps to `write` to flush the dirty victim block first.
3. **`write` (`3'd2`)**: Asserts `memory_write` to write `victim_data` back to `{victim_tag, req_index, 2'b00}`. Waits for `mem_done`, then transitions to `mem_read`.
4. **`mem_read` (`3'd3`)**: Asserts `memory_read` for `req_address` to fetch the missing 128-bit line. Waits for `mem_done`, then transitions to `refill`.
5. **`refill` (`3'd4`)**: Writes `mem_data` (on a read miss) or `updated_block` (on a write-allocate miss) into `block_replace`, sets `valid = 1` and `dirty = req_write`, pulses `fifo_update`, and returns to `idle`.

---

## **Status**

- **Verification Status:** Verified in **RTL simulation only** (not tested on an FPGA board).
- **Top-Level Read Output:** In `code.v`, `cpu_read_data` is currently an internal wire driven by `word_selector`. Expose **`output [31:0] cpu_read_data`** on `top` if your testbench samples read outputs at the top level.[cite: 1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
