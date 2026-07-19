module top(input clk, input rst, input cpu_read,
            input cpu_write,input cpu_address,
            input [31:0] cpu_write_data,
             input  [31:0] addr);
    reg [20:0] cpu_tag;
    reg [8:0] cpu_index;
    reg [1:0] cpu_offset;
    address_decoder ad(addr,cpu_tag,cpu_index,cpu_offset);

    reg[127:0] storage_read_data [0:3];
    reg [1:0] hit_way;
    reg [127:0] cache_line;
    way_selector ws(storage_read_data, hit_way, cache_line);

    reg [20:0]storage_tag[0:3];
    reg storage_valid[0:3];
    reg hit;
    comparator comp(cpu_tag,storage_tag, storage_valid,hit,hit_way);

    reg [31:0]cpu_read_data;
    word_selector WS(cache_line, cpu_offset,cpu_read_data);

    reg mem_done;
    reg [127:0]mem_data;
    reg [1:0]block_replace;
    reg new_cache_line;
    
    reg victim_dirty;
    reg [127:0]victim_data;
    reg [8:0]victim_set_index;
    reg [20:0]victim_tag;
    reg cpu_ready;
    reg memory_read, memory_write;
    reg [31:0]mem_address;
    reg [127:0] mem_write_data;
    reg storage_write_en;
    reg [1:0]storage_write_way;
    reg [127:0]storage_write_data;
    reg [20:0]storage_write_tag;
    reg storage_write_valid;
    reg storage_write_dirty;

    controller cntrl(clk, rst, cpu_read, cpu_write, hit,
                    hit_way, mem_done,mem_data,cpu_tag,
                    cpu_address,block_replace,new_cache_line,
                    victim_dirty, victim_data, victim_set_index,
                    victim_tag, cpu_write_data,cpu_ready,
                    memory_read, memory_write, mem_address,
                    mem_write_data,storage_write_en,
                    storage_write_way,storage_write_data,
                    storage_write_tag,storage_write_valid,
                    storage_write_dirty
                     );

    write_update wu(hit?cache_line:mem_data, cpu_write_data,
                    cpu_offset,new_cache_line);


    fifo f(clk,rst,!hit, cpu_index,block_replace);

    memory mm(clk,rst, memory_read, memory_write, mem_address,
                mem_write_data, mem_done, mem_data);
    
    cache_str str(clkl, rst, storage_write_en, cpu_index,
                    hit?hit_way:block_replace, storage_write_data,
                    storage_write_tag,storage_write_valid,
                    storage_write_dirty,block_replace,
                    victim_data, victim_tag, victim_dirty,
                    storage_read_data, storage_tag,
                    storage_valid,storage_write_dirty,
                    cache_line);
endmodule
