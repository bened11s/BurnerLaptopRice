-- Von matugen erzeugt (BurnerLaptopRice) – nicht von Hand bearbeiten.
-- Neu erzeugen: rice-wall <bild>
return {
<* for name, value in colors *>
	{{name}} = "{{value.default.hex_stripped}}",
<* endfor *>
}
