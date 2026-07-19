module controller(input clk,
                    input rst,
                    input cpu_read,
                    input cpu_write,
                    input hit,
                    input [1:0]hit_way,

                    input mem_done,
                    input [127:0] mem_data,

                    input [20:0] tag,
                    input [31:0]cpu_address,

                    input [1:0] block_replace,
                    input [127:0] updated_block,

                    input victim_dirty,
                    input [127:0]victim_data,
                    input [8:0]req_set_index,
                    input [20:0]victim_tag,
                    input [31:0] cpu_data,

                    output reg cpu_ready,

                    output reg memory_read,
                    output reg memory_write,
                    output reg [31:0] mem_address,
                    output reg [127:0] mem_write_data,

                    output reg storage_write_en,
                    output reg [1:0]storage_write_way,
                    output reg [127:0]storage_write_data,
                    output reg [20:0]storage_write_tag,
                    output reg storage_write_valid,
                    output reg storage_write_dirty,
                    output reg [31:0] req_cpu_data,

                    output  fifo_update

                    );
parameter idle    = 3'd0;
parameter check    = 3'd1;
parameter write = 3'd2;
parameter mem_read  = 3'd3;
parameter refill =  3'd4;
reg [2:0]current_state, next_state;
reg [31:0] req_address;
reg [20:0] req_tag;
reg req_read;
reg req_write;
reg [8:0] req_index;

assign fifo_update=(current_state==refill);

always@(posedge clk or posedge rst) begin
    if(rst) current_state<=idle;
    else current_state<=next_state;
end

always@(*)begin
    next_state=current_state;
    case(current_state)
    idle : if(cpu_read||cpu_write)next_state=check;

    check: begin
        if(hit ) next_state=idle;
        else if(victim_dirty) next_state=write;
        else next_state=mem_read;
    end

    write: begin
        if(mem_done)next_state=mem_read;
    end

    mem_read: begin
        if(mem_done )next_state=refill;
    end

    refill :     
        next_state = idle;

        default:
        next_state = idle;
        
    endcase

end

always @(posedge clk or posedge rst) begin
    if(rst) begin
        req_address <= 0;
        req_tag <= 0;
        req_read <= 0;
        req_write <= 0;
        req_cpu_data<=0;
        req_index<=0;
    end
    else if(current_state == idle && (cpu_read || cpu_write)) begin
        req_address <= cpu_address;
        req_tag <= tag;
        req_read <= cpu_read;
        req_write <= cpu_write;
        req_cpu_data<=cpu_data;
        req_index <= req_set_index;
    end
end

always@(*)begin
    case(current_state)
    idle: begin

        cpu_ready = 1'b1;

        memory_read  = 1'b0;
        memory_write = 1'b0;
        mem_address  = 32'd0;
        mem_write_data = 128'd0;

        storage_write_en    = 1'b0;
        storage_write_way   = 2'd0;
        storage_write_data  = 128'd0;
        storage_write_tag   = 21'd0;
        storage_write_valid = 1'b0;
        storage_write_dirty = 1'b0;
    end

    check : begin

        if(hit) begin
            if(req_write)begin
                storage_write_en    = 1'b1;
                storage_write_way   = hit_way;
                storage_write_data  = updated_block;
                storage_write_tag   = req_tag;
                storage_write_valid = 1'b1;
                storage_write_dirty = 1'b1; 
                cpu_ready = 1'b1;    

                memory_read  = 1'b0;
                memory_write = 1'b0;
                mem_address  = 32'd0;
                mem_write_data = 128'd0;       
            end

            else begin
                cpu_ready = 1'b1;

                memory_read  = 1'b0;
                memory_write = 1'b0;
                mem_address  = 32'd0;
                mem_write_data = 128'd0;

                storage_write_en    = 1'b0;
                storage_write_way   = 2'd0;
                storage_write_data  = 128'd0;
                storage_write_tag   = 21'd0;
                storage_write_valid = 1'b0;
                storage_write_dirty = 1'b0;
            end
        end

        else begin
        memory_read  = 1'b0;
        memory_write = 1'b0;
        mem_address  = 32'd0;
        mem_write_data = 128'd0;

        storage_write_en    = 1'b0;
        storage_write_way   = 2'd0;
        storage_write_data  = 128'd0;
        storage_write_tag   = 21'd0;
        storage_write_valid = 1'b0;
        storage_write_dirty = 1'b0;

        cpu_ready=0;
    end
    end

    write: begin
        cpu_ready = 1'b0;

        memory_read  = 1'b0;
        memory_write = 1'b1;
        mem_address  = {victim_tag, req_index,2'b00};
        mem_write_data = victim_data;

        storage_write_en    = 1'b0;
        storage_write_way   = 2'd0;
        storage_write_data  = 128'd0;
        storage_write_tag   = 21'd0;
        storage_write_valid = 1'b0;
        storage_write_dirty = 1'b0;
    end

    mem_read: begin
        cpu_ready = 1'b0;

        memory_read  = 1'b1;
        memory_write = 1'b0;
        mem_address  = req_address;
        mem_write_data = 128'd0;

        storage_write_en    = 1'b0;
        storage_write_way   = 2'd0;
        storage_write_data  = 128'd0;
        storage_write_tag   = 21'd0;
        storage_write_valid = 1'b0;
        storage_write_dirty = 1'b0;
    end

    refill: begin
        cpu_ready = 1'b0;
        

        memory_read  = 1'b0;
        memory_write = 1'b0;
        mem_address  = 32'd0;
        mem_write_data = 128'd0;

        storage_write_en    = 1'b1;
        storage_write_way   = block_replace;
        if(req_read)
        storage_write_data  = mem_data;
        else begin
        storage_write_data = updated_block;
        end
        storage_write_tag   = req_tag;
        storage_write_valid = 1'b1;
        storage_write_dirty = req_write;
    end

    default: begin
        cpu_ready = 1'b0;

        memory_read  = 1'b0;
        memory_write = 1'b0;
        mem_address  = 32'd0;
        mem_write_data = 128'd0;

        storage_write_en    = 1'b0;
        storage_write_way   = 2'd0;
        storage_write_data  = 128'd0;
        storage_write_tag   = 21'd0;
        storage_write_valid = 1'b0;
        storage_write_dirty = 1'b0;
    end
    endcase
end

endmodule
