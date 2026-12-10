/* vita-elf-create appends the module's import and export tables after the last
   code section, in the gap before the data segment. The default linker script
   leaves that gap to chance, and builds failed whenever the code happened to end
   within a few KiB of a 64 KiB boundary. Reserve at least 8 KiB for the tables. */
SECTIONS
{
  . = . + 0x2000;
}
INSERT AFTER .eh_frame;
