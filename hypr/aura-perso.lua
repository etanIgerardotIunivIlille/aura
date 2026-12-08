-- SPDX-FileCopyrightText: © 2026 Etan Gerardot
-- SPDX-License-Identifier: GPL-3.0-or-later

-- ---------- Tes raccourcis ----------
--
-- AuraBind remplace un raccourci même si Aura l'utilise déjà.
-- Quelques exemples, à décommenter en retirant les deux tirets :

-- AuraBind("SUPER + J", hl.dsp.exec_cmd("firefox"))
-- AuraBind("SUPER + SHIFT + J", hl.dsp.exec_cmd("discord"))
-- AuraBind("SUPER + U", hl.dsp.exec_cmd("steam"))

-- Pour libérer une touche qu'Aura utilise et que tu veux rendre
-- à une application :
-- AuraUnbind("SUPER + O")


-- ---------- Tes règles de fenêtres ----------
--
-- Par exemple, ouvrir Discord toujours sur le bureau 4 :
-- pcall(function()
--     hl.window_rule({ match = "class:discord", workspace = 4 })
-- end)


-- ---------- Tes réglages du compositeur ----------
--
-- Par exemple, changer la vitesse du curseur ou la disposition
-- du clavier :
-- pcall(function()
--     hl.config({ input = { sensitivity = 0.2 } })
-- end)
