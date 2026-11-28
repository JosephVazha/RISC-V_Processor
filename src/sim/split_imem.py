#!/usr/bin/env python3
from pathlib import Path
import sys

def split(input_file):
    lanes = [[], [], [], []]

    with open(input_file, "r") as f:
        for line_num, line in enumerate(f,1):
            instruction  = line.strip()
            
            if not instruction or instruction.startswith("#"):
                continue
            
            if len(instruction) != 8:
                raise ValueError(f"Incorrect instr length for line {line_num}, got '{line}'")
            
            try:
                int(instruction, 16)
            except ValueError:
                raise ValueError(f"Invalid hex for line {line_num}")            
                        
            lanes[0].append(instruction[6:8])
            lanes[1].append(instruction[4:6])
            lanes[2].append(instruction[2:4])
            lanes[3].append(instruction[0:2])
    
        for i in range(4):
            filename = f"program{i}.txt"
            with open(filename, "w") as f:
                f.write("\n".join(lanes[i]) + "\n")
            print(f"Created {filename}: {len(lanes[i])} bytes")
split(sys.argv[1])
















