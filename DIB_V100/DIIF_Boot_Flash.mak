SHELL = cmd.exe

#
# ZDS II Make File - DIIF_Boot, Flash
#

CC = @C:\PROGRA~1\ZiLOG\ZDSII_~1.1\bin\eZ80cc
ASM = @C:\PROGRA~1\ZiLOG\ZDSII_~1.1\bin\eZ80asm
LINK = @C:\PROGRA~1\ZiLOG\ZDSII_~1.1\bin\eZ80link
LIB = @C:\PROGRA~1\ZiLOG\ZDSII_~1.1\bin\eZ80lib
WEBTOC = @C:\PROGRA~1\ZiLOG\ZDSII_~1.1\bin\mkwebpage

CFLAGS =  \
 -alias -asm -bitfieldsize:24 -charsize:8 -const:ROM -debug  \
 -define:_EZ80F91 -define:_EZ80ACCLAIM! -doublesize:32 -NOexpmac  \
 -floatsize:32 -NOfplib -NOgenprintf -globalcopy -globalcse  \
 -globalfold -intsize:24 -intsrc -intrinsic -jmpopt -keepasm  \
 -keeplst -list -NOlistinc -localcopy -localcse -localfold  \
 -longsize:32 -loopopt -optspeed -maxerrs:50 -NOmodsect -peephole  \
 -NOpromote -quiet -sdiopt -shortsize:16  \
 -stdinc:"C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\std;C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\zilog"  \
 -strict -NOwatch -cpu:EZ80F91  \
 -asmsw:" -cpu:EZ80F91 -define:_EZ80ACCLAIM!=1 -include:C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\std;C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\zilog"

AFLAGS =  \
 -debug -define:_EZ80ACCLAIM!=1 -genobj -NOigcase  \
 -include:"C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\std;C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\zilog"  \
 -list -NOlistmac -name -pagelen:56 -pagewidth:80 -quiet -sdiopt  \
 -warn -NOzmasm -cpu:EZ80F91

OUTDIR = D:\PROJ\Accuray\Orion\DMU\Boot\

Flash: DIIF_Boot

deltarget: 
	@if exist D:\PROJ\Accuray\Orion\DMU\Boot\DIIF_Boot.lod  \
            del D:\PROJ\Accuray\Orion\DMU\Boot\DIIF_Boot.lod
	@if exist D:\PROJ\Accuray\Orion\DMU\Boot\DIIF_Boot.hex  \
            del D:\PROJ\Accuray\Orion\DMU\Boot\DIIF_Boot.hex

clean: 
	@if exist D:\PROJ\Accuray\Orion\DMU\Boot\DIIF_Boot.lod  \
            del D:\PROJ\Accuray\Orion\DMU\Boot\DIIF_Boot.lod
	@if exist D:\PROJ\Accuray\Orion\DMU\Boot\DIIF_Boot.hex  \
            del D:\PROJ\Accuray\Orion\DMU\Boot\DIIF_Boot.hex
	@if exist D:\PROJ\Accuray\Orion\DMU\Boot\zsldevinit.obj  \
            del D:\PROJ\Accuray\Orion\DMU\Boot\zsldevinit.obj
	@if exist D:\PROJ\Accuray\Orion\DMU\Boot\UART.obj  \
            del D:\PROJ\Accuray\Orion\DMU\Boot\UART.obj
	@if exist D:\PROJ\Accuray\Orion\DMU\Boot\BOOT.obj  \
            del D:\PROJ\Accuray\Orion\DMU\Boot\BOOT.obj
	@if exist D:\PROJ\Accuray\Orion\DMU\Boot\INFO.obj  \
            del D:\PROJ\Accuray\Orion\DMU\Boot\INFO.obj
	@if exist D:\PROJ\Accuray\Orion\DMU\Boot\FLASH.obj  \
            del D:\PROJ\Accuray\Orion\DMU\Boot\FLASH.obj
	@if exist D:\PROJ\Accuray\Orion\DMU\Boot\cstartup.obj  \
            del D:\PROJ\Accuray\Orion\DMU\Boot\cstartup.obj
	@if exist D:\PROJ\Accuray\Orion\DMU\Boot\vectors24.obj  \
            del D:\PROJ\Accuray\Orion\DMU\Boot\vectors24.obj
	@if exist D:\PROJ\Accuray\Orion\DMU\Boot\init_params_f91.obj  \
            del D:\PROJ\Accuray\Orion\DMU\Boot\init_params_f91.obj

rebuildall: clean Flash

relink: deltarget Flash

LIBS = 

OBJS =  \
            D:\PROJ\Accuray\Orion\DMU\Boot\zsldevinit.obj  \
            D:\PROJ\Accuray\Orion\DMU\Boot\UART.obj  \
            D:\PROJ\Accuray\Orion\DMU\Boot\BOOT.obj  \
            D:\PROJ\Accuray\Orion\DMU\Boot\INFO.obj  \
            D:\PROJ\Accuray\Orion\DMU\Boot\FLASH.obj  \
            D:\PROJ\Accuray\Orion\DMU\Boot\cstartup.obj  \
            D:\PROJ\Accuray\Orion\DMU\Boot\vectors24.obj  \
            D:\PROJ\Accuray\Orion\DMU\Boot\init_params_f91.obj

DIIF_Boot: $(OBJS)
	 $(LINK)  @D:\PROJ\Accuray\Orion\DMU\Boot\DIIF_Boot_Flash.linkcmd

D:\PROJ\Accuray\Orion\DMU\Boot\zsldevinit.obj :  \
            D:\PROJ\Accuray\Orion\DMU\Boot\zsldevinit.asm  \
            C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\zilog\intvect.inc
	 $(ASM)  $(AFLAGS) D:\PROJ\Accuray\Orion\DMU\Boot\zsldevinit.asm

D:\PROJ\Accuray\Orion\DMU\Boot\UART.obj :  \
            D:\PROJ\Accuray\Orion\DMU\Boot\UART.C  \
            C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\std\Format.h  \
            C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\std\Stdarg.h  \
            C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\std\Stddef.h  \
            C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\std\Stdio.h  \
            C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\std\CTYPE.H  \
            C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\std\Stdio.h  \
            C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\zilog\defines.h  \
            C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\zilog\ez80.h  \
            C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\zilog\eZ80L92.h  \
            C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\zilog\ez80.h  \
            C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\zilog\ez80190.h  \
            C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\zilog\ez80F91.h  \
            C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\zilog\ez80F92.h  \
            C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\zilog\ez80F93.h  \
            C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\zilog\gpio.h  \
            C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\zilog\uart.h  \
            C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\zilog\uartdefs.h  \
            D:\PROJ\Accuray\Orion\DMU\Boot\BOOT.H  \
            D:\PROJ\Accuray\Orion\DMU\Boot\UART.H
	 $(CC)  $(CFLAGS) D:\PROJ\Accuray\Orion\DMU\Boot\UART.C

D:\PROJ\Accuray\Orion\DMU\Boot\BOOT.obj :  \
            D:\PROJ\Accuray\Orion\DMU\Boot\BOOT.C  \
            C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\std\Format.h  \
            C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\std\Stdarg.h  \
            C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\std\Stddef.h  \
            C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\std\Stdio.h  \
            C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\std\CTYPE.H  \
            C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\std\Stdio.h  \
            C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\zilog\defines.h  \
            C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\zilog\ez80.h  \
            C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\zilog\eZ80L92.h  \
            C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\zilog\ez80.h  \
            C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\zilog\ez80190.h  \
            C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\zilog\ez80F91.h  \
            C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\zilog\ez80F92.h  \
            C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\zilog\ez80F93.h  \
            C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\zilog\gpio.h  \
            C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\zilog\uart.h  \
            C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\zilog\uartdefs.h  \
            D:\PROJ\Accuray\Orion\DMU\Boot\BOOT.H  \
            D:\PROJ\Accuray\Orion\DMU\Boot\FLASH.H  \
            D:\PROJ\Accuray\Orion\DMU\Boot\INFO.H  \
            D:\PROJ\Accuray\Orion\DMU\Boot\UART.H
	 $(CC)  $(CFLAGS) D:\PROJ\Accuray\Orion\DMU\Boot\BOOT.C

D:\PROJ\Accuray\Orion\DMU\Boot\INFO.obj :  \
            D:\PROJ\Accuray\Orion\DMU\Boot\INFO.C  \
            C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\std\Format.h  \
            C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\std\Stdarg.h  \
            C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\std\Stddef.h  \
            C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\std\Stdio.h  \
            C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\std\CTYPE.H  \
            C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\std\Stdio.h  \
            C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\zilog\defines.h  \
            C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\zilog\ez80.h  \
            C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\zilog\eZ80L92.h  \
            C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\zilog\ez80.h  \
            C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\zilog\ez80190.h  \
            C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\zilog\ez80F91.h  \
            C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\zilog\ez80F92.h  \
            C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\zilog\ez80F93.h  \
            C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\zilog\gpio.h  \
            C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\zilog\uart.h  \
            C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\zilog\uartdefs.h  \
            D:\PROJ\Accuray\Orion\DMU\Boot\BOOT.H  \
            D:\PROJ\Accuray\Orion\DMU\Boot\INFO.H  \
            D:\PROJ\Accuray\Orion\DMU\Boot\UART.H
	 $(CC)  $(CFLAGS) D:\PROJ\Accuray\Orion\DMU\Boot\INFO.C

D:\PROJ\Accuray\Orion\DMU\Boot\FLASH.obj :  \
            D:\PROJ\Accuray\Orion\DMU\Boot\FLASH.C  \
            C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\std\Format.h  \
            C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\std\Stdarg.h  \
            C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\std\Stddef.h  \
            C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\std\Stdio.h  \
            C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\std\CTYPE.H  \
            C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\std\Stdio.h  \
            C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\zilog\defines.h  \
            C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\zilog\ez80.h  \
            C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\zilog\eZ80L92.h  \
            C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\zilog\ez80.h  \
            C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\zilog\ez80190.h  \
            C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\zilog\ez80F91.h  \
            C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\zilog\ez80F92.h  \
            C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\zilog\ez80F93.h  \
            C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\zilog\gpio.h  \
            C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\zilog\uart.h  \
            C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\zilog\uartdefs.h  \
            D:\PROJ\Accuray\Orion\DMU\Boot\BOOT.H  \
            D:\PROJ\Accuray\Orion\DMU\Boot\FLASH.H  \
            D:\PROJ\Accuray\Orion\DMU\Boot\UART.H
	 $(CC)  $(CFLAGS) D:\PROJ\Accuray\Orion\DMU\Boot\FLASH.C

D:\PROJ\Accuray\Orion\DMU\Boot\cstartup.obj :  \
            D:\PROJ\Accuray\Orion\DMU\Boot\cstartup.asm
	 $(ASM)  $(AFLAGS) D:\PROJ\Accuray\Orion\DMU\Boot\cstartup.asm

D:\PROJ\Accuray\Orion\DMU\Boot\vectors24.obj :  \
            D:\PROJ\Accuray\Orion\DMU\Boot\vectors24.asm
	 $(ASM)  $(AFLAGS) D:\PROJ\Accuray\Orion\DMU\Boot\vectors24.asm

D:\PROJ\Accuray\Orion\DMU\Boot\init_params_f91.obj :  \
            D:\PROJ\Accuray\Orion\DMU\Boot\init_params_f91.asm  \
            C:\PROGRA~1\ZiLOG\ZDSII_~1.1\include\zilog\ez80F91.inc
	 $(ASM)  $(AFLAGS) D:\PROJ\Accuray\Orion\DMU\Boot\init_params_f91.asm

