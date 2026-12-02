# La musica del trono en openMSX: F5, entrar en el castillo 3 del reino (como tools/imagenes.py), quitar los demonios,
# poner el trono (tipo 9) en la habitacion, F034 = 0xFF, bajar 100 cuadros y grabar el PSG por cuadros en
# work/omsx_psg_trono.txt (como tools/omsx_psg.tcl).
set throttle off
set mute on
set ::reg 0
set ::linea {}
set ::graba 0
set ::n 0
set ::f [open [file normalize work/omsx_psg_trono.txt] w]
debug set_watchpoint write_io 0xA0 {} { set ::reg [expr {$::wp_last_value & 0x0F}] }
debug set_watchpoint write_io 0xA1 {$::reg <= 13} { lappend ::linea "$::reg:$::wp_last_value" }
debug set_bp 0x91D9 {} {
    if {$::graba} { puts $::f [join $::linea " "]; incr ::n; if {$::n == 1100} { close $::f; exit } }
    set ::linea {}
}
proc entra {} {
    set k [debug read memory 0xF03D]
    set p [expr {[debug read memory [expr {0xBA05 + 2*$k}]] | ([debug read memory [expr {0xBA06 + 2*$k}]] << 8)}]
    set b0 [debug read memory [expr {$p + 6}]]; set b1 [debug read memory [expr {$p + 7}]]
    set h [expr {(((($b1 << 8) | $b0) * 8) & 0xFFFF) >> 8}]
    debug write memory 0xF1F6 [expr {($b0 << 3) & 0xFF}]; debug write memory 0xF1F4 [expr {(($h << 3) - 1) & 0xFF}]
    debug write memory 0xF06E 2; debug write memory 0xF06C 1
    after time 1 trono
}
proc trono {} {
    for {set i 0} {$i < 48} {incr i} { debug write memory [expr {0xF181 + $i}] 0 }
    debug write memory 0xF181 9; debug write memory 0xF182 [debug read memory 0xF07C]; debug write memory 0xF183 1
    debug write memory 0xF034 0xFF
    after time 0.2 { set ::graba 1; keymatrixdown 8 0x40; after time 1.666 { keymatrixup 8 0x40 } }
}
set ::hecho 0
debug set_bp 0x8031 {!$::hecho} { set ::hecho 1; keymatrixdown 7 0x02; after time 0.2 { keymatrixup 7 0x02; after time 1 entra } }
