//-----------------------------------------------------------------------------
// calc_pkg - shared types for the calculator verification environment
//-----------------------------------------------------------------------------
package calc_pkg;

  // Calculator operations (must match the DUT encoding)
  typedef enum bit [1:0] {
    OP_PLUS  = 2'b00,
    OP_MINUS = 2'b01,
    OP_MULT  = 2'b10,
    OP_DIV   = 2'b11
  } oper_e;

endpackage
