# Vuelca la VRAM y la RAM (0xF000-0xFFFF) de openMSX en dos momentos, sincronizado con el codigo:
# - al pasar por el bucle principal (0x8031) por primera vez, con el titulo pintado;
# - 120 cuadros despues de pulsar F5, en el mapa del reino.
set ::paso 0
proc vuelca {nombre} {
    set f [open [file normalize work/omsx_$nombre.vram] wb]; puts -nonewline $f [debug read_block VRAM 0 16384]; close $f
    set f [open [file normalize work/omsx_$nombre.ram] wb]; puts -nonewline $f [debug read_block memory 0xF000 4096]; close $f
}
debug set_bp 0x8031 {$::paso == 0} { set ::paso 1; vuelca titulo; after frame { keymatrixdown 7 0x02 }; after time 0.5 { keymatrixup 7 0x02; after time 3 { vuelca mapa; entra }  } }

# entrar en el castillo 3 de la lista del reino como tools/imagenes.py (F1F6/F1F4 la puerta, F06E = 2, F06C = 1)
proc entra {} {
    set k [debug read memory 0xF03D]
    set p [expr {[debug read memory [expr {0xBA05 + 2*$k}]] | ([debug read memory [expr {0xBA06 + 2*$k}]] << 8)}]
    set b0 [debug read memory [expr {$p + 6}]]; set b1 [debug read memory [expr {$p + 7}]]
    set x [expr {($b0 << 3) & 0xFF}]
    set h [expr {(((($b1 << 8) | $b0) * 8) & 0xFFFF) >> 8}]
    set y [expr {(($h << 3) - 1) & 0xFF}]
    debug write memory 0xF1F6 $x; debug write memory 0xF1F4 $y
    debug write memory 0xF06E 2; debug write memory 0xF06C 1
    after time 2 { vuelca castillo; exit }
}
