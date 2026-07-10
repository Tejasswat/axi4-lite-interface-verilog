module axi_subordinate #(
    parameter MEM_DEPTH = 4
    )(
    input wire ACLK,
    input wire ARESETn,
    
    input wire [31:0] AWADDR,
    input wire AWVALID,
    output reg AWREADY,
    input wire [2:0] AWPROT,
    
    input wire [31:0] WDATA,
    input wire WVALID,
    output reg WREADY,
    input wire [3:0] WSTRB,
    
    output reg [1:0] BRESP,
    output reg BVALID,
    input wire BREADY,
    
    input wire [31:0] ARADDR,
    input wire ARVALID,
    output reg ARREADY,
    input wire [2:0] ARPROT,
    
    output reg [31:0] RDATA,
    output reg [1:0] RRESP,
    output reg RVALID,
    input wire RREADY    
    );
    
    reg [31:0] memory [0 : MEM_DEPTH - 1]; 
    
    reg [31:0] write_addr_reg;
    reg [31:0] write_data_reg;
    reg [3:0] write_strb_reg; 
    
    reg aw_done;
    reg w_done;
     
    always @(posedge ACLK or negedge ARESETn) begin 
        if (!ARESETn) begin            
            AWREADY        <= 1'b1;
            aw_done        <= 1'b0;
            write_addr_reg <= 32'd0;
        end
        
        else begin
            if (AWVALID && AWREADY) begin
                AWREADY <= 1'b0;
                write_addr_reg <= AWADDR;
                aw_done <= 1'b1;
            end
            
            else if (BVALID && BREADY) begin
                AWREADY <= 1'b1;
                aw_done <= 1'b0;
            end
        end
    end
    
    always @(posedge ACLK or negedge ARESETn) begin
        if(!ARESETn) begin
            WREADY <= 1'b1;
            w_done <= 1'b0;
            write_data_reg <= 32'd0;
            write_strb_reg <= 4'd0;
        end
        else begin
            if (WVALID && WREADY) begin
                WREADY <= 1'b0;
                w_done <= 1'b1;
                write_data_reg <= WDATA;
                write_strb_reg <= WSTRB;
            end
            else if (BVALID && BREADY) begin
                WREADY <= 1'b1;
                w_done <= 1'b0;
            end
        end
    end
    
    always @(posedge ACLK or negedge ARESETn) begin
        if (!ARESETn) begin
            BVALID <= 1'b0;
            BRESP <= 2'b00;
        end
        else begin
            if (aw_done && w_done && !BVALID) begin
                BVALID <= 1'b1;
                if (write_addr_reg[31:2] < MEM_DEPTH) begin
                    if (write_strb_reg[0]) 
                        memory[write_addr_reg[3:2]][7:0]   <= write_data_reg[7:0];
                    if (write_strb_reg[1]) 
                        memory[write_addr_reg[3:2]][15:8]  <= write_data_reg[15:8];
                    if (write_strb_reg[2]) 
                        memory[write_addr_reg[3:2]][23:16] <= write_data_reg[23:16];
                    if (write_strb_reg[3]) 
                        memory[write_addr_reg[3:2]][31:24] <= write_data_reg[31:24];
                    
                    BRESP <= 2'b00;
                end
                else 
                    BRESP <= 2'b10;
            end
            else if (BVALID && BREADY) begin
                BVALID <= 1'b0;
            end
        end
    end
    
    always @(posedge ACLK or negedge ARESETn) begin
        if (!ARESETn) begin
            ARREADY <= 1'b1; 
            RVALID  <= 1'b0;
            RRESP   <= 2'b00;
            RDATA   <= 32'd0;
        end
        else begin
            if (ARVALID && ARREADY) begin
                ARREADY <= 1'b0;
                if (ARADDR[31:2] < MEM_DEPTH) begin
                    RDATA   <= memory[ARADDR[3:2]]; 
                    RRESP   <= 2'b00;
                end else begin
                    RDATA   <= 32'h0000_0000;
                    RRESP   <= 2'b10;
                end
                RVALID  <= 1'b1;
            end
            
            else if (RVALID && RREADY) begin
                RVALID  <= 1'b0;
                ARREADY <= 1'b1; 
            end
        end
    end
endmodule