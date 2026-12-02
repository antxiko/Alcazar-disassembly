#!/usr/bin/env python3
"""EL CONTENIDO de la web de esta ROM: lo unico que es de este juego.

jekyll.py y make_web.py son la maquinaria y no llevan dentro el nombre de
ningun juego: lo leen de aqui.

Todas las cifras de aqui estan medidas sobre esta ROM, con las herramientas
de tools/: CODIGO y DATOS los imprime tools/presupuesto.py (make sanity),
INSTRUCCIONES, COMENTARIOS y RUTINAS los da tools/densidad.py (make densidad:
"de N" rutinas, "N instrucciones, M comentarios").
"""

NOMBRE = "Alcazar - The Forgotten Fortress"
EDITOR = "Activision / Pony Canyon"
ANIO = 1985
REPOSITORIO = "https://github.com/antxiko/Alcazar-disassembly"
SHA1 = "807676038cbba043b8099eba9c5840a4811a7e59"

CODIGO = 9449
DATOS = 6935
RUTINAS = 542
INSTRUCCIONES = 4669
COMENTARIOS = 1870


def densidad(idioma):
    """El porcentaje comentado, con la coma o el punto de cada idioma."""
    d = "%.1f" % (100.0 * COMENTARIOS / INSTRUCCIONES)
    return d.replace(".", ",") if idioma == "es" else d


PIE_LEGAL = {
    "es": "<em>Alcazar - The Forgotten Fortress</em> es un juego de Activision (Tom Loughry) para MSX, de 1985, "
          "publicado por Pony Canyon en un cartucho de 16 KB. Todos los derechos sobre el juego siguen siendo de sus "
          "titulares. Este trabajo es de preservaci&oacute;n, estudio y documentaci&oacute;n, y la imagen de la ROM "
          "no se distribuye.",
    "en": "<em>Alcazar - The Forgotten Fortress</em> is a 1985 Activision game (by Tom Loughry) for the MSX, "
          "published by Pony Canyon on a 16 KB cartridge. All rights in the game remain with their holders. This is "
          "preservation, study and documentation work, and the ROM image is not distributed.",
}

PORTADA = {
    "es": dict(
        titulo="Alcazar - The Forgotten Fortress - desensamblado comentado",
        claim="Un explorador cruza un reino lleno de castillos para llegar al Alc&aacute;zar y sentarse en su trono. "
              "Por el camino recoge pistolas, cuerdas, balsas y anillos, y se las ve con tigres, grifos, genios y "
              "otros seis demonios. Todas las im&aacute;genes salen de ejecutar el cartucho.",
        ficha=["Activision / Pony Canyon - <b>(c) 1985</b>",
               "Cartucho de <b>16 KB</b> (cabecera en 0x8000)",
               "<b>MSX</b>", "Volcado <b>80767603...</b>"],
        aviso="<b>Aqu&iacute; no hay capturas.</b> Cada imagen sale de <b>ejecutar la ROM</b> en un Z80 escrito en "
              "Python; t&iacute;tulo, mapa y habitaciones, cotejados con la VRAM de openMSX.",
    ),
    "en": dict(
        titulo="Alcazar - The Forgotten Fortress - commented disassembly",
        claim="An explorer crosses a kingdom full of castles to reach the Alcazar and sit on its throne. On the way "
              "he picks up guns, ropes, rafts and rings, and deals with tigers, griffins, genies and six other "
              "demons. Every picture comes from running the cartridge.",
        ficha=["Activision / Pony Canyon - <b>(c) 1985</b>",
               "<b>16 KB</b> cartridge (header at 0x8000)",
               "<b>MSX</b>", "Dump <b>80767603...</b>"],
        aviso="<b>There are no screenshots here.</b> Every picture comes from <b>running the ROM</b> on a Z80 "
              "written in Python; title, map and rooms, checked against openMSX's VRAM.",
    ),
}

PAGINAS = [
    [("THE-GAME.html", "LA-PARTIDA.html", "The game", "La partida",
      "the four kingdoms, the castles, the rooms, the controls and the four difficulty levels",
      "los cuatro reinos, los castillos, las habitaciones, los mandos y los cuatro niveles"),
     ("THE-DEMONS.html", "LOS-DEMONIOS.html", "The demons", "Los demonios",
      "the seven demons, how many bullets each one takes, what kills them and how they warn you",
      "los siete demonios, cu&aacute;ntas balas aguanta cada uno, qu&eacute; los mata y c&oacute;mo avisan"),
     ("THE-OBJECTS.html", "LOS-OBJETOS.html", "The objects", "Los objetos",
      "the eleven objects, which castle hands out each one and what changes with the level",
      "los once objetos, qu&eacute; castillo reparte cada uno y qu&eacute; cambia con el nivel"),
     ("THE-SPRITES.html", "LOS-DIBUJOS.html", "The sprites", "Los dibujos",
      "every sprite drawing in the cartridge and who puts it on screen, measured by playing",
      "todos los dibujos de sprites del cartucho y qui&eacute;n los pone, medido jugando"),
     ("THE-TEXTS.html", "LOS-TEXTOS.html", "The texts", "Los textos",
      "the game's own font and every text in the ROM", "la fuente del juego y todos los textos de la ROM"),
     ("THE-SOUND.html", "EL-SONIDO.html", "The sound", "El sonido",
      "the two tunes in MP3, checked against openMSX, the effects and the sound chip that is not there",
      "las dos m&uacute;sicas en MP3, cotejadas con openMSX, los efectos y el chip de sonido que no est&aacute;")],
    [("CURIOSITIES.html", "CURIOSIDADES.html", "Curiosities", "Curiosidades",
      "the VDP registers inside the cartridge header, a game with no BIOS, two writes into the ROM",
      "los registros del VDP en la cabecera del cartucho, un juego sin BIOS, dos escrituras en la ROM"),
     ("SECRETS-AND-BUGS.html", "SECRETOS-Y-FALLOS.html", "Secrets and bugs", "Secretos y fallos",
      "hidden keys, a level with no raft, code nobody calls",
      "teclas escondidas, un nivel sin balsa, c&oacute;digo que nadie llama")],
    [("UNDER-THE-HOOD.html", "POR-DENTRO.html", "Under the hood", "Por dentro",
      "rebuilding the ROM, the interrupt that runs the whole game, the RAM, the compression and the tools",
      "rehacer la ROM, la interrupci&oacute;n que lleva todo el juego, la RAM, la compresi&oacute;n y las herramientas")],
]

# Repositorio nuevo: no hay paginas viejas que redirigir.
VIEJAS = {}

LOGOTIPO = "titulo.png"
