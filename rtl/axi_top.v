module axi_top (
    input wire ACLK,
    input wire ARESETn,
    
    input wire write_start,
    input wire [31:0] target_write_addr,
    input wire [31:0] target_write_data,
    input wire [3:0]  target_write_strb,
    input wire [2:0]  target_awprot,
    output wire write_done,
    output wire [1:0] write_resp_out,
    
    input wire read_start,
    input wire [31:0] target_read_addr,
    input wire [2:0]  target_arprot,
    output wire [31:0] read_data_out,
    output wire read_done,
    output wire [1:0] read_resp_out
);

    wire [31:0] awaddr;
    wire awvalid;
    wire awready;
    wire [2:0] awprot;
    
    wire [31:0] wdata;
    wire wvalid;
    wire wready;
    wire [3:0] wstrb;
    
    wire [1:0] bresp;
    wire bvalid;
    wire bready;
    
    wire [31:0] araddr;
    wire arvalid;
    wire arready;
    wire [2:0] arprot;
    
    wire [31:0] rdata;
    wire [1:0] rresp;
    wire rvalid;
    wire rready;

    axi_master u_master (
        .ACLK(ACLK),             .ARESETn(ARESETn),
        .AWADDR(awaddr),         .AWVALID(awvalid), .AWREADY(awready), .AWPROT(awprot),
        .WDATA(wdata),           .WVALID(wvalid),   .WREADY(wready),   .WSTRB(wstrb),
        .BRESP(bresp),           .BVALID(bvalid),   .BREADY(bready),
        .ARADDR(araddr),         .ARVALID(arvalid), .ARREADY(arready), .ARPROT(arprot),
        .RDATA(rdata),           .RRESP(rresp),     .RVALID(rvalid),   .RREADY(rready),
        
        .write_start(write_start),
        .target_write_addr(target_write_addr),
        .target_write_data(target_write_data),
        .target_write_strb(target_write_strb),
        .target_awprot(target_awprot),
        .write_done(write_done),
        .write_resp_out(write_resp_out),
        
        .read_start(read_start),
        .target_read_addr(target_read_addr),
        .target_arprot(target_arprot),
        .read_data_out(read_data_out),
        .read_done(read_done),
        .read_resp_out(read_resp_out)
    );

    axi_subordinate #(
        .MEM_DEPTH(16)
    ) u_subordinate (
        .ACLK(ACLK),             .ARESETn(ARESETn),
        .AWADDR(awaddr),         .AWVALID(awvalid), .AWREADY(awready), .AWPROT(awprot),
        .WDATA(wdata),           .WVALID(wvalid),   .WREADY(wready),   .WSTRB(wstrb),
        .BRESP(bresp),           .BVALID(bvalid),   .BREADY(bready),
        .ARADDR(araddr),         .ARVALID(arvalid), .ARREADY(arready), .ARPROT(arprot),
        .RDATA(rdata),           .RRESP(rresp),     .RVALID(rvalid),   .RREADY(rready)
    );

endmodule