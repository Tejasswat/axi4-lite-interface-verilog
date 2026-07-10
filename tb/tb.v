`timescale 1ns / 1ps

module tb_axi();

    reg ACLK;
    reg ARESETn;
    
    reg write_start;
    reg [31:0] target_write_addr;
    reg [31:0] target_write_data;
    reg [3:0]  target_write_strb;
    reg [2:0]  target_awprot;
    wire write_done;
    wire [1:0] write_resp_out;
    
    reg read_start;
    reg [31:0] target_read_addr;
    reg [2:0]  target_arprot;
    wire [31:0] read_data_out;
    wire read_done;
    wire [1:0] read_resp_out;

    axi_top uut (
        .ACLK(ACLK),                             .ARESETn(ARESETn),
        .write_start(write_start),               .target_write_addr(target_write_addr),
        .target_write_data(target_write_data),   .target_write_strb(target_write_strb),
        .target_awprot(target_awprot),           .write_done(write_done),
        .write_resp_out(write_resp_out),
        
        .read_start(read_start),                 .target_read_addr(target_read_addr),
        .target_arprot(target_arprot),           .read_data_out(read_data_out),
        .read_done(read_done),                   .read_resp_out(read_resp_out)
    );

    always #5 ACLK = ~ACLK;

    initial begin
        $dumpfile("axi_waveform.vcd");
        $dumpvars(0, tb_axi);

        ACLK = 0;
        ARESETn = 0;
        write_start = 0;
        read_start = 0;
        target_write_addr = 32'd0;
        target_write_data = 32'd0;
        target_write_strb = 4'b1111; // Default to full 32-bit write
        target_awprot     = 3'b000;
        target_read_addr  = 32'd0;
        target_arprot     = 3'b000;

        #20; 
        ARESETn = 1;
        #20;

        // TEST 1: Standard Write (Address 8)
        target_write_addr = 32'h0000_0008; 
        target_write_data = 32'hABCDEFAB;
        target_write_strb = 4'b1111;
        write_start = 1;
        #10; write_start = 0;
        wait(write_done == 1'b1); #20;

        // TEST 2: Standard Read (Address 8)
        target_read_addr  = 32'h0000_0008;
        read_start = 1;
        #10; read_start = 0;
        wait(read_done == 1'b1); #20;

        // TEST 3: Simultaneous Write (Addr 12) and Read (Addr 8)
        target_write_addr = 32'h0000_000C; 
        target_write_data = 32'h12345678;
        target_read_addr  = 32'h0000_0008;
        write_start = 1; read_start  = 1;
        #10; write_start = 0; read_start  = 0;
        wait(write_done == 1'b1 && read_done == 1'b1); #20;

        // TEST 4: Error Checking (Out of Bounds Address) -> Look for resp = 2'b10
        target_write_addr = 32'h0000_0100; 
        target_write_data = 32'hBAD0BAD0;
        target_read_addr  = 32'h0000_0100;
        write_start = 1; read_start  = 1;
        #10; write_start = 0; read_start  = 0;
        wait(write_done == 1'b1 && read_done == 1'b1); #20;

        // TEST 5: Partial Write using WSTRB!
        // We will write 0x9999 to the bottom 16 bits of Address 8, leaving the top intact.
        // Expected result in memory[2]: 0xABCD9999
        target_write_addr = 32'h0000_0008; 
        target_write_data = 32'h99999999;
        target_write_strb = 4'b0011; // Only write the bottom 2 bytes!
        write_start = 1;
        #10; write_start = 0;
        wait(write_done == 1'b1); #20;

        $finish;
    end
endmodule