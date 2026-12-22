# INP Project 2 — Consonant-Modulated Vowel Cipher (MIPS64)

MIPS64 assembly implementation of a consonant-modulated vowel cipher for the **Computer Systems Design (INP 2025)** course at FIT, Brno University of Technology, targeting the [EduMIPS64](https://edumips.org/) pipeline simulator.

## Attribution

[`xseryra00.s`](xseryra00.s) is based on the FIT VUT Brno INP 2025 starter template (`hello.s`), which provided the initial `.data` layout (`msg`, `cipher`, `params_sys5`) and the unmodified halt / output routine (`syscall 0` and `print_string` using `syscall 5`). The cipher constants (`vowels`, `asciiOffset`, `overflowSub`) and encryption routine (`main` through `end`) are original coursework.

## How It Works

The program reads a NUL-terminated lowercase string from `msg`, writes the encrypted result to `cipher`, and prints it via `print_string`:

- **Vowels (`a`, `e`, `i`, `o`, `u`, `y`):** Shifted forward in the alphabet by the current shift key. If the resulting ASCII code exceeds `'z'` (`>= 123`), `26` is subtracted to wrap cyclically back into `a`–`z`.
- **Consonants:** Copied to `cipher` unchanged and update the shift key to their 1-based alphabet position (`ASCII - 96`, so `'a' = 1` through `'z' = 26`).
- **Initial key & consecutive vowels:** Before the first consonant, the shift key defaults to `'z'` (`122 - 96 = 26`). Consecutive vowels reuse the last consonant's shift key.

### Register Usage

| Register | Purpose |
| --- | --- |
| `r1` | Read pointer into `msg` |
| `r2` | Write pointer into `cipher` |
| `r3` | Current character being processed |
| `r5` | Active vowel shift offset (initialized to `26`) |
| `r8`, `r9`, `r10` | Scratch registers and pointer into `vowels` (`"aeiyou"`) |
| `r4`, `r14`, `r31` | String pointer, `syscall 5` parameter address, and return address for `print_string` |

## Prerequisites & Running

- Java Runtime Environment (JRE)
- [EduMIPS64](https://edumips.org/) simulator (tested with `edumips64-1.3.0.jar`, downloadable from the [EduMIPS64 releases](https://github.com/EduMIPS64/edumips64/releases))

Open the assembly file in the EduMIPS64 GUI:

```bash
java -jar edumips64-1.3.0.jar -f xseryra00.s
```

Run the program with `F4` (or single-step the pipeline with `F7`, reset with `Ctrl+R`). The encrypted output is printed in EduMIPS64's I/O window.

## Example

With the default `msg` value `"rastislavsery"`:

```text
input:  r   a   s   t   i   s   l   a   v   s   e   r   y
shift:     +18         +20         +12         +19     +18
output: r   s   s   t   c   s   l   m   v   s   x   r   q
```

Output: `rsstcslmvsxrq`

## Testing

To test other inputs, edit the `.asciiz` literal at `msg:` in [`xseryra00.s`](xseryra00.s), reload the file in EduMIPS64, and run (`F4`). For example, `"marcelazachariasova"` encrypts to `"mnrchlmzachirasshvw"`.

## Limitations & Implementation Notes

- **Input constraints:** Expects lowercase ASCII letters `a`–`z` only, up to 30 characters (`cipher` reserves 31 bytes including the NUL terminator).
- **NUL termination:** The loop does not explicitly write a trailing `0` byte to `cipher`, relying on `.space 31` being zero-initialized in EduMIPS64 memory.
- **EduMIPS64 GUI vs. headless CLI:** The code uses the WinMIPS64 pseudo-instruction `beqz` rather than standard MIPS64 `beq rX, r0, label`. EduMIPS64's GUI accepts and runs it (with WinMIPS64 compatibility warnings if enabled), whereas EduMIPS64 1.3.0's headless CLI (`-hl`) refuses to load files that trigger parser warnings and does not attach a stdout writer for `syscall 5`.
- **Unused register:** `r6` is loaded with `122` (`'z'`) during setup in `main` and not referenced afterward (wraparound checks use `slti r8, r3, 123`).

## References

- [EduMIPS64](https://edumips.org/)
- [EduMIPS64 MIPS64 Instruction Set Documentation](https://edumips64.readthedocs.io/en/latest/instructions.html)
