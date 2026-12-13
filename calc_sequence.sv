//-----------------------------------------------------------------------------
// Sequences
//   calc_base_seq   - common helper for directed items
//   calc_rand_seq   - constrained-random traffic
//   calc_corner_seq - directed corner cases (overflow, underflow, div by zero)
//-----------------------------------------------------------------------------
class calc_base_seq extends uvm_sequence #(calc_seq_item);

  `uvm_object_utils(calc_base_seq)

  function new(string name = "calc_base_seq");
    super.new(name);
  endfunction

  // Send one directed operation (inline constraints override the soft defaults)
  task send(oper_e op, bit [31:0] a, bit [31:0] b);
    calc_seq_item it = calc_seq_item::type_id::create("it");
    start_item(it);
    if (!it.randomize() with { operator == op; operand1 == a; operand2 == b; })
      `uvm_error("SEQ", "randomize() failed for directed item")
    finish_item(it);
  endtask

endclass

//-----------------------------------------------------------------------------
class calc_rand_seq extends calc_base_seq;

  `uvm_object_utils(calc_rand_seq)

  int unsigned num_items = 200;

  function new(string name = "calc_rand_seq");
    super.new(name);
  endfunction

  virtual task body();
    repeat (num_items) begin
      calc_seq_item it = calc_seq_item::type_id::create("it");
      start_item(it);
      if (!it.randomize())
        `uvm_error("SEQ", "randomize() failed")
      finish_item(it);
    end
  endtask

endclass

//-----------------------------------------------------------------------------
class calc_corner_seq extends calc_base_seq;

  `uvm_object_utils(calc_corner_seq)

  function new(string name = "calc_corner_seq");
    super.new(name);
  endfunction

  virtual task body();
    oper_e     ops[4]   = '{OP_PLUS, OP_MINUS, OP_MULT, OP_DIV};
    bit [31:0] bvals[5] = '{0, 1, 50, 32'h0001_0000, 32'hFFFF_FFFF};

    // Every operation against every class of second operand
    foreach (ops[i])
      foreach (bvals[j])
        send(ops[i], 32'h1234_5678, bvals[j]);

    // Addition: zero and 32-bit overflow (wrap-around)
    send(OP_PLUS,  0,             0);
    send(OP_PLUS,  32'hFFFF_FFFF, 1);
    send(OP_PLUS,  32'hFFFF_FFFF, 32'hFFFF_FFFF);
    // Subtraction: negative result must return 0
    send(OP_MINUS, 5,             10);
    send(OP_MINUS, 0,             32'hFFFF_FFFF);
    send(OP_MINUS, 0,             0);
    send(OP_MINUS, 32'hFFFF_FFFF, 32'hFFFF_FFFF);
    // Multiplication: zero, identity and overflow
    send(OP_MULT,  0,             32'hFFFF_FFFF);
    send(OP_MULT,  1,             1);
    send(OP_MULT,  32'h0001_0000, 32'h0001_0000);
    send(OP_MULT,  32'hFFFF_FFFF, 32'hFFFF_FFFF);
    // Division: divide by zero must return 0
    send(OP_DIV,   100,           0);
    send(OP_DIV,   0,             0);
    send(OP_DIV,   32'hFFFF_FFFF, 1);
    send(OP_DIV,   7,             32'hFFFF_FFFF);
    send(OP_DIV,   1,             1);
  endtask

endclass
