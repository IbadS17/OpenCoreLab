DefinitionBlock ("","SSDT",2,"OCLAB","HPEG",1) {
 External (\_SB.PC00.PEG1._OFF, MethodObj)
 Device (DGPU) {
   Name (_HID,"DGPU0000")
   Method (_INI,0,NotSerialized) {
     If (_OSI ("Darwin")) {
       If (CondRefOf (\_SB.PC00.PEG1._OFF)) { \_SB.PC00.PEG1._OFF () }
     }
   }
 }
}
