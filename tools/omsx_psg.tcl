# Lo que el juego escribe en el PSG en openMSX, para cotejarlo con tools/musica.py: pulsa F5 al llegar al bucle
# principal por primera vez (0x8031) y apunta en work/omsx_psg.txt una linea por cuadro (cada entrada en la
# interrupcion, 0x91D9) con las escrituras "registro:valor" (0xA0 el registro, 0xA1 el valor; 14 y 15 no).
set throttle off
set mute on
set ::reg 0
set ::linea {}
set ::f [open [file normalize work/omsx_psg.txt] w]
set ::n 0
set ::empezado 0
debug set_watchpoint write_io 0xA0 {} { set ::reg [expr {$::wp_last_value & 0x0F}] }
debug set_watchpoint write_io 0xA1 {$::reg <= 13} { lappend ::linea "$::reg:$::wp_last_value" }
debug set_bp 0x91D9 {$::empezado} {
    puts $::f [join $::linea " "]; set ::linea {}; incr ::n
    if {$::n == 5400} { close $::f; exit }
}
debug set_bp 0x8031 {!$::empezado} { set ::empezado 1; keymatrixdown 7 0x02; after time 0.2 { keymatrixup 7 0x02 } }
