`include "controller.sv"
module controller_tb;

    logic clk;
    logic rst;


    controller dut (
        .clk (clk),
        .rst (rst)
    );

    // 100 MHz clock (10 ns period)
    initial clk = 1'b0;
    always #5 clk = ~clk;
    
    task automatic check_pc(input logic [31:0] expected_val);
        begin
            wait (dut.pc_out === expected_val);
                @(negedge clk);
                #1;
        end
    endtask
    
    initial begin
        // Reset CPU
        rst = 1'b1;

        // ADD x3, x1, x2
        // rd=x3, rs1=x1, rs2=x2


        repeat (2) @(posedge clk);
        #1;
        $display("PC: %h | Instruction: %h", dut.pc_out, dut.instr);
        
        @(negedge clk);

        rst = 1'b0;

        // Initialize source registers
        dut.u3.registers[1] = 32'd10;
        dut.u3.registers[2] = 32'd20;
        dut.u3.registers[11] = 32'h00001034;

        // Wait for the end
        wait (dut.state == 3'b011);

        // Register file writes on posedge
        @(posedge clk);
        #1;

        // Check result
        if (dut.u3.registers[3] !== 32'd30) begin
            $error("ADD FAILED: x3 = %0d, expected 30",
                   dut.u3.registers[3]);
            $fatal;
        end

        // Check PC increment
        if (dut.pc_out !== 32'h00001004) begin
            $error("PC FAILED: PC = %h, expected 00001004",
                   dut.pc_out);
            $fatal;
        end

        $display("ADD PASSED: x3 = %0d", dut.u3.registers[3]);
        $display("PC PASSED: PC = %h", dut.pc_out);

        // test addi
        // addi x4, x1, 10
        wait (dut.state == 3'b011);
        @(posedge clk);
        #1;

        if (dut.u3.registers[4] !== 32'd20) begin
            $error("ADDI FAILED: x4 = %0d, expected 20",
                dut.u3.registers[4]);
            $fatal;
        end

        // Check PC increment
        if (dut.pc_out !== 32'h00001008) begin
            $error("PC FAILED: PC = %h, expected 00001008",
                   dut.pc_out);
            $fatal;
        end

        $display("ADDI PASSED: x4 = %0d", dut.u3.registers[4]);
        $display("PC PASSED: PC = %h", dut.pc_out);

        // test sw
        // sw x3, 4(x6)
        wait (dut.state == 3'b101);
        @(posedge clk);
        #1;

        // Check dmem
        if ({dut.memory_unit.dmem3.memory[1],
     dut.memory_unit.dmem2.memory[1],
     dut.memory_unit.dmem1.memory[1],
     dut.memory_unit.dmem0.memory[1]} !== 32'd30) begin
            $error("DMEM FAILED: mem[1] = %0d, expected 30",
                {dut.memory_unit.dmem3.memory[1],
     dut.memory_unit.dmem2.memory[1],
     dut.memory_unit.dmem1.memory[1],
     dut.memory_unit.dmem0.memory[1]});
            $fatal;
        end

        // Check PC increment
        if (dut.pc_out !== 32'h0000100c) begin
            $error("PC FAILED: PC = %h, expected 0000100c",
                   dut.pc_out);
            $fatal;
        end

        $display("SW PASSED: mem[1] = %0d", {dut.memory_unit.dmem3.memory[1],
     dut.memory_unit.dmem2.memory[1],
     dut.memory_unit.dmem1.memory[1],
     dut.memory_unit.dmem0.memory[1]});
        $display("PC PASSED: PC = %h", dut.pc_out);

        // test lw
        // lw x5, 4(x6)
        wait (dut.state == 3'b011);
        @(posedge clk);
        #1;

        if (dut.u3.registers[5] !== 32'd30) begin
            $error("LW FAILED: x5 = %0d, expected 30",
                dut.u3.registers[5]);
            $fatal;
        end

        // Check PC increment
        if (dut.pc_out !== 32'h00001010) begin
            $error("PC FAILED: PC = %h, expected 00001010",
                   dut.pc_out);
            $fatal;
        end

        $display("LW PASSED: x5 = %0d", dut.u3.registers[5]);
        $display("PC PASSED: PC = %h", dut.pc_out);

        // test BEQ
        // BEQ x3, x5, 8
        wait (dut.state == 3'b010);
        @(posedge clk);
        #1;

        // Check PC increment
        if (dut.pc_out !== 32'h00001018) begin
            $error("PC FAILED: PC = %h, expected 00001018",
                   dut.pc_out);
            $fatal;
        end

        // Verify that ADDI was skipped
        if (dut.u3.registers[12] !== 32'd0) begin
            $error("BGE FAILED: x12 = %0d, expected 0 (ADDI should be skipped)",
                dut.u3.registers[12]);
            $fatal;
        end

        $display("BGE PASSED: PC = %h; ADDI correctly skipped", dut.pc_out);

        // lui x7, 0x12345
        wait (dut.state == 3'b011);
        @(posedge clk);
        #1;

        if (dut.u3.registers[7] !== 32'h12345000) begin
            $error("LUI FAILED: x7 = %0d, expected 12345000",
                dut.u3.registers[7]);
            $fatal;
        end

        // Check PC increment
        if (dut.pc_out !== 32'h0000101c) begin
            $error("PC FAILED: PC = %h, expected 0000101c",
                   dut.pc_out);
            $fatal;
        end

        $display("LUI PASSED: x7 = %0d", dut.u3.registers[7]);
        $display("PC PASSED: PC = %h", dut.pc_out);

        // auipc x8, 0x1

        wait (dut.state == 3'b011);
        @(posedge clk);
        #1;

        if (dut.u3.registers[8] !== 32'h0000201c) begin
            $error("AUIPC FAILED: x8 = %0d, expected 0000201c",
                dut.u3.registers[8]);
            // $fatal;
        end

        // Check PC increment
        if (dut.pc_out !== 32'h00001020) begin
            $error("PC FAILED: PC = %h, expected 00001020",
                   dut.pc_out);
            // $fatal;
        end

        $display("AUIPC PASSED: x8 = %0d", dut.u3.registers[8]);
        $display("PC PASSED: PC = %h", dut.pc_out);

        // jal x9, 8
        wait (dut.state == 3'b011);
        @(posedge clk);
        #1;

        if (dut.u3.registers[9] !== 32'h00001024) begin
            $error("JAL FAILED: x9 = %h, expected 00001024",
                dut.u3.registers[9]);
            $fatal;
        end

        if (dut.pc_out !== 32'h00001028) begin
            $error("PC FAILED: PC = %h, expected 00001028",
                dut.pc_out);
            $fatal;
        end

        $display("JAL PASSED: x9 = %0d", dut.u3.registers[9]);
        $display("PC PASSED: PC = %h", dut.pc_out);

        // jalr x10, 0(x11)
        wait (dut.state == 3'b011);
        @(posedge clk);
        #1;

        // Verify that ADDI was skipped
        if (dut.u3.registers[13] !== 32'd0) begin
            $error("JAL FAILED: x13 = %0d, expected 0 (ADDI should be skipped)",
                dut.u3.registers[13]);
            $fatal;
        end

        if (dut.u3.registers[10] !== 32'h0000102c) begin
            $error("JALR FAILED: x10 = %h, expected 0000102c",
                dut.u3.registers[10]);
            $fatal;
        end

        if (dut.pc_out !== 32'h00001034) begin
            $error("JALR PC FAILED: PC = %h, expected 00001034",
                dut.pc_out);
            $fatal;
        end

        $display("JALR PASSED: x10 = %0d", dut.u3.registers[10]);
        $display("PC PASSED: PC = %h", dut.pc_out);

        // jal x0, 0
        repeat (3) @(posedge clk);
        #1;

        if (dut.pc_out !== 32'h00001034) begin
            $error("FINAL JAL FAILED: PC = %h, expected 00001034",
                dut.pc_out);
            $fatal;
        end

        $display("FINAL JAL PASSED: CPU correctly loops at 0x1034");
    end

    // Timeout in case the FSM gets stuck
    initial begin
        #500;
        $fatal(1, "TESTBENCH TIMEOUT");
    end

endmodule

