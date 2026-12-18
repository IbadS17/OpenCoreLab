DefinitionBlock ("","SSDT",2,"OCLAB","HPGPIO",1) {
 External (\GPHD, FieldUnitObj)
 Scope (\) { Method (_INI,0,NotSerialized) {
   If (_OSI ("Darwin")) { Store (Zero, GPHD) }
 } }
}
