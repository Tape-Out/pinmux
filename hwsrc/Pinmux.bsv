package Pinmux;

import Vector::*;
import RegIf::*;
import PinmuxRegs::*;

// 本包不认识任何总线：对外只给中立的 RegIf，接哪种总线由 wrap 或装配决定。
typedef struct {
  Bool padctl;
  Bool lock;
} PinmuxCfg;

// 焊盘那一侧的控制线，字段名照 ICS55 的 PBMUX 单元来，装配时直接对上。
interface PadCtl#(numeric type pins);
  (* always_ready, result = "pad_od" *) method Bit#(pins) od;
  (* always_ready, result = "pad_pu" *) method Bit#(pins) pu;
  (* always_ready, result = "pad_pd" *) method Bit#(pins) pd;
  (* always_ready, result = "pad_cs" *) method Bit#(pins) cs;
  (* always_ready, result = "pad_ds" *) method Bit#(TMul#(pins, 2)) ds;
  (* always_ready, result = "pad_ie" *) method Bit#(pins) ie;
endinterface

interface PinmuxPins#(numeric type pins, numeric type funcs);
  // 各功能块送来的输出与方向，一路一份
  (* always_ready, always_enabled, prefix = "" *)
  method Action func_o((* port = "func_o" *) Bit#(TMul#(pins, funcs)) v);
  (* always_ready, always_enabled, prefix = "" *)
  method Action func_oe((* port = "func_oe" *) Bit#(TMul#(pins, funcs)) v);
  // 回给各功能块的输入：每路都看得到焊盘，选中与否由功能块自己判断
  (* always_ready, result = "func_i" *) method Bit#(pins) func_i;

  (* always_ready, result = "pad_o"  *) method Bit#(pins) pad_o;
  (* always_ready, result = "pad_oe" *) method Bit#(pins) pad_oe;
  (* always_ready, always_enabled, prefix = "" *)
  method Action pad_i((* port = "pad_i" *) Bit#(pins) v);
endinterface

interface PinmuxIfc#(numeric type aw, numeric type dw,
                     numeric type pins, numeric type funcs);
  interface RegIf#(aw, dw) regs;
  interface PinmuxPins#(pins, funcs) pins_if;
  interface PadCtl#(pins)            pad;
endinterface

module mkPinmux#(PinmuxCfg cfg)(PinmuxIfc#(aw, dw, pins, funcs))
    provisos (Mul#(TDiv#(dw, 8), 8, dw), Add#(_a, 12, aw), Add#(_b, 4, dw),
              Add#(_c, 1, dw), Add#(_d, 2, dw), Add#(_e, 32, dw));

  function Reg#(t) roReg(t init) = interface Reg;
    method t _read = init;
    method Action _write(t _) = noAction;
  endinterface;

  PinmuxRegsIfc#(aw, dw, pins, funcs) r <- mkPinmuxRegs(
      PinmuxRegsCfg { padctl: cfg.padctl, lock: cfg.lock });

  Reg#(Bool) locked     = roReg(False);
  Reg#(Bool) permLocked = roReg(False);
  if (cfg.lock) begin
    locked     <- mkReg(False);
    permLocked <- mkReg(False);
    rule drive_lock_sts;
      r.lock_sts_locked_in(pack(locked));
      r.lock_sts_perm_in(pack(permLocked));
    endrule
  end

  Bit#(8) p8 = fromInteger(valueOf(pins));
  Bit#(8) f8 = fromInteger(valueOf(funcs));
  rule drive_id;
    r.arch_id_in(32'h0600_0003);
    r.cap_in({ p8, f8, 14'h0, pack(cfg.lock), pack(cfg.padctl) });
    r.version_in(32'h0001_0000);
  endrule

  Wire#(Bit#(TMul#(pins, funcs))) fo  <- mkBypassWire;
  Wire#(Bit#(TMul#(pins, funcs))) foe <- mkBypassWire;
  Wire#(Bit#(pins))               pi  <- mkBypassWire;

  // 选择在编译期完全展开成每针一个 mux，不产生查表
  function Bit#(1) pick(Bit#(TMul#(pins, funcs)) src, Integer p);
    Bit#(1) v = 0;
    for (Integer f = 0; f < valueOf(funcs); f = f + 1)
      if (r.sel[p] == fromInteger(f)) v = src[f * valueOf(pins) + p];
    return v;
  endfunction

  function Bit#(pins) muxed(Bit#(TMul#(pins, funcs)) src);
    Bit#(pins) o = 0;
    for (Integer p = 0; p < valueOf(pins); p = p + 1)
      o[p] = pick(src, p);
    return o;
  endfunction

  // PBMUX 数据手册：PU 与 PD 不能同时为高，两只 50 kΩ 会在焊盘上对冲。
  // 寄存器照收，两位都置上时两根都不出
  Bit#(pins) puReg = pack(r.pad_pu);
  Bit#(pins) pdReg = pack(r.pad_pd);

  Bit#(32) keyLock   = 32'h5049_4E4C; // "PINL"
  Bit#(32) keyUnlock = 32'h5049_4E55; // "PINU"
  Bit#(32) keyPerm   = 32'h5049_4E50; // "PINP"

  interface RegIf regs;
    method ActionValue#(RegRsp#(dw)) access(RegReq#(aw, dw) req);
      Bit#(12) a = truncate(req.addr);
      if (cfg.lock && req.write && a == 12'h800) begin
        Bit#(32) kd = truncate(req.wdata);
        if (kd == keyLock) begin
          locked <= True;
          return RegRsp { rdata: 0, err: False };
        end else if (kd == keyPerm) begin
          locked <= True;
          permLocked <= True;
          return RegRsp { rdata: 0, err: False };
        end else if (kd == keyUnlock) begin
          if (permLocked) begin
            return RegRsp { rdata: 0, err: True };
          end else begin
            locked <= False;
            return RegRsp { rdata: 0, err: False };
          end
        end else begin
          return RegRsp { rdata: 0, err: True };
        end
      end else if (cfg.lock && req.write && locked && a < 12'h800) begin
        return RegRsp { rdata: 0, err: True };
      end else if (cfg.lock && !req.write && a == 12'h804) begin
        return RegRsp { rdata: zeroExtend({ pack(permLocked), pack(locked) }), err: False };
      end else begin
        let rsp <- r.regs.access(req);
        return rsp;
      end
    endmethod
  endinterface
  interface PinmuxPins pins_if;
    method Action func_o(Bit#(TMul#(pins, funcs)) v);  fo._write(v);  endmethod
    method Action func_oe(Bit#(TMul#(pins, funcs)) v); foe._write(v); endmethod
    method Bit#(pins) func_i = pi;
    method Bit#(pins) pad_o  = muxed(fo);
    method Bit#(pins) pad_oe = muxed(foe);
    method Action pad_i(Bit#(pins) v); pi._write(v); endmethod
  endinterface
  interface PadCtl pad;
    method Bit#(pins) od = cfg.padctl ? pack(r.pad_od) : 0;
    method Bit#(pins) pu = cfg.padctl ? (puReg & ~pdReg) : 0;
    method Bit#(pins) pd = cfg.padctl ? (pdReg & ~puReg) : 0;
    method Bit#(pins) cs = cfg.padctl ? pack(r.pad_cs) : 0;
    method Bit#(TMul#(pins, 2)) ds = cfg.padctl ? pack(r.pad_ds) : 0;
    // IE 为低时单元送回核的恒为 0。原来没接出去，集成的人得自己找地方接死；
    // 复位全开与接高等价，特性关掉时常开
    method Bit#(pins) ie = cfg.padctl ? pack(r.pad_ie) : '1;
  endinterface
endmodule

endpackage
