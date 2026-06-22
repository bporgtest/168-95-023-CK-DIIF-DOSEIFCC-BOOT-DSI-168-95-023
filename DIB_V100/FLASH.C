/*
|==============================================================================
|  FLASH.C  - AT49BV162 FLASH routines for BOOT loader
|
|  This module has routines to support the basic FLASH operations
|  on an external Atmel AT49BV162 flash device.
|
|  Routines in this module:
|   AT_FLASH_INIT() -  Look for AT Flash code
|   AT_FLASH_MENU() -  AT49BV162 FLASH command menu
|   AT_FLASH_SHOW_ID() - show AT49BV162 FLASH ID codes
|   AT_FLASH_ERASE() - erase AT49BV162 FLASH device
|   AT_FLASH_WRITE()  - write BYTE to AT49BV162 FLASH memory
|   AT_FLASH_UNLOCKED()  -  check if AT49BV162 flash is currently unlocked
|   AT_FLASH_UNLOCK()  -  unlock AT49BV162 FLASH
|   AT_FLASH_LOCK()  -  lock AT49BV162 FLASH
|   AT_FLASH_VERIFY_CKSUM() -  compute checksum of FLASH bank
|   AT_FLASH_SET_CKSUM() -  compute and store checksum bytes
|   AT_FLASH_CHK()  -  check for erased FLASH
|   AT_FLASH_RUN_APP() - launch application code
|
|==============================================================================
*/

#include <eZ80.h>
#include <stdio.h>       // printf...
#include <ctype.h>       // isprint()
#include "boot.h"
#include "uart.h"    

#define FLASH_C
#include "flash.h"     // global defines
#undef  FLASH_C

/*
|------------------------------------------------------
|    AT_FLASH_INIT() -  Look for AT Flash code
|------------------------------------------------------
*/
void AT_flash_init(void)
{
    if(AT_flash_chk()){
        printf("\nAT Flash app found @%06Xh", AT_FLASH_BASE);
        at_flash_found = 1;
        at_flash_cksum_ok = AT_flash_verify_cksum();
    }
    else {
        printf("\nNo app found in AT Flash @%06Xh", AT_FLASH_BASE);
        at_flash_found = 0;
        at_flash_cksum_ok = 0;
    }
}

/*
|------------------------------------------------------
|    AT_FLASH_MENU() -  AT49BV162 FLASH command menu
|------------------------------------------------------
*/
void AT_flash_menu(void)
{
    char c;

    printf("\nAT FLASH Cmds,  1=Unlock, 2=Erase, 3=Cksum, 4=Lock, 5=ID: ");
    c = getchar();  /* get character (if available) */
    echochar(c);     // echo if printable
    if(c == (char)'1'){   /* Unlock */
        AT_flash_unlock();
        printf("\nAT Flash Commands: Unlocked");
    }
    else if(c == (char)'2'){  /* Erase */
        if(AT_flash_unlocked()) {
            printf("\nOK to erase AT49BV162 FLASH? (Y/N): ");
            c = getupperchar();
            echochar(c);     // echo if printable
            if(c == 'Y'){
                printf("\nErasing Flash");
                AT_flash_erase();
                printf(" done.");
            }
            clr_load_cnt();
        }
        putchar('\n');
    }
    else if(c == (char)'3'){  /* Set Checksum */
        if(AT_flash_unlocked()){
            printf("\nOK to Write AT Flash checksum (Y/N): ");
            c = getupperchar();
            echochar(c);     // echo if printable
            if(c == 'Y') {
                putchar('\n');
                AT_flash_set_cksum();
            }
            putchar('\n');
        }
    }
    else if(c == (char)'4'){   /* Lock */
        AT_flash_lock();
        printf("\nAT Flash Commands: Locked");
    }
    else if(c == (char)'5'){  /* show Device ID Codes */
        AT_flash_show_id();
    }
    printf("\n");
}

/*
|--------------------------------------------------------
|   AT_FLASH_SHOW_ID() - show AT49BV162 FLASH ID codes
|--------------------------------------------------------
*/
void AT_flash_show_id(void)
{
    BYTE *addr;   
    BYTE man_code, dev_code;

    addr = (BYTE *)AT_FLASH_BASE;

    // the address passed is the base address of the flash.
    // Setup PRODUCT_IDENTIFICATION_ENTRY MODE
    *(addr + 0xAAA) = FLASH_CODE_AA ;
    *(addr + 0x554) = FLASH_CODE_55 ;
    *(addr + 0xAAA) = ID_IN_CODE_90 ;

    // get the manufacturer code and device code
    man_code = *addr ;
    dev_code = *(addr + 2 ) ;
    *(addr) = ID_OUT_CODE_F0; /* exit ID mode */

    // print the manufacturer code and device code
    printf("\nManufacturer code: %02Xh -> ", man_code ) ;
    if(man_code == ATMEL_MAN_CODE)
        printf("Atmel");
    else  
        printf("Unknown" ) ;
    printf("\nDevice code: %02Xh -> ", dev_code);
    if(dev_code == ATM_ID_BV162A)
        printf("AT49BV162A") ;
    else if(dev_code == ATM_ID_BV162AT) 
        printf("AT49BV162AT") ;
    else  
        printf("Unknown" ) ;
}


/*
|--------------------------------------------------------
|   AT_FLASH_ERASE() - erase AT49BV162 FLASH device
|
|   This routine will erase the application area of the
|   AT49BV162 external Flash device.
|--------------------------------------------------------
*/
void AT_flash_erase(void)
{
    BYTE *addr;   
    BYTE val;

    if(at_lock_key == 0xAA55){
        addr = (BYTE *)AT_FLASH_BASE;
        while (addr < (BYTE *)AT_FLASH_END){
//            printf("\nErase Sector @:%06X ", addr);

            // setup the Sector Erase command
            *( addr + 0xAAA ) = FLASH_CODE_AA ;
            *( addr + 0x554 ) = FLASH_CODE_55 ;
            *( addr + 0xAAA ) = CMD_ERASE_SETUP ;

            *( addr + 0xAAA ) = FLASH_CODE_AA ;
            *( addr + 0x554 ) = FLASH_CODE_55 ;
            *( addr ) = CMD_ERASE_CONFIRM ; // Erasing the sector

            do {
                val = *addr ;
            }while ((val & BIT_ERASE_DONE)==0);  

            putchar('.');
            if(addr < (BYTE *)(AT_FLASH_BASE+0x010000))
                addr += 0x002000;   /* 8K sector size */
            else
                addr += 0x010000;   /* 64K sectors size */

        }
        at_flash_cksum_ok = 0;   /* after erase, checksum is not longer valid */
    }

}



/*
|-------------------------------------------------------------------
|   AT_FLASH_WRITE()  - write BYTE to AT49BV162 FLASH memory
|-------------------------------------------------------------------
*/
void AT_flash_write(UINT24 addr, BYTE val)
{
    volatile BYTE *dp;                  // pointer used for writing FLASH
    volatile BYTE *base_addr;

    /* ignore any writes outside APP area */
    if( (at_lock_key != 0xAA55)    /* must be unlocked */
      || (addr < AT_FLASH_BASE) 
      || (addr > AT_FLASH_END) )
        return;

    // setup the Program command for the device.
    base_addr = (BYTE *)(addr & AT49BV162_MASK_BITS);
    *( base_addr + 0xAAA ) = FLASH_CODE_AA ;
    *( base_addr + 0x554 ) = FLASH_CODE_55 ;
    *( base_addr + 0xAAA ) = CMD_PROGRAM ;

    dp = (BYTE *) addr;         // initialize the write pointer
    *dp = val;   // write the BYTE into FLASH
    do {
        // loop till when the same data read back that means the byte is written
        // onto the device.   Device will return D7 complimented until the write is complete,
        // then returns correct data.
    }while(val != *dp);

}


/*
|-----------------------------------------------------------------------------
|    AT_FLASH_UNLOCKED()  -  check if AT49BV162 flash is currently unlocked
|-----------------------------------------------------------------------------
*/
BYTE AT_flash_unlocked(void)
{

    if(at_lock_key == 0xAA55){
        return(1);
    }
    else{
        printf("\nAT FLASH locked!\n");
        return(0);
    }
}


/*
|-------------------------------------------------------------------
|    AT_FLASH_UNLOCK()  -  unlock AT49BV162 FLASH
|-------------------------------------------------------------------
*/
BYTE AT_flash_unlock(void)
{
    at_lock_key = 0xAA55;
}

/*
|-------------------------------------------------------------------
|    AT_FLASH_LOCK()  -  lock AT49BV162 FLASH
|-------------------------------------------------------------------
*/
BYTE AT_flash_lock(void)
{
    at_lock_key = 0;
}

/*
|-------------------------------------------------------------------
|   AT_FLASH_VERIFY_CKSUM() -  compute checksum of FLASH bank
|
|   Checksum is summation of all bytes from APP_BASE to APP_END,
|   not including the checksum bytes at APP_END-1, APP_END.
|
|-------------------------------------------------------------------
*/
BYTE AT_flash_verify_cksum(void)
{
    BYTE * cp;              // pointer used for reading FLASH
    UINT24 cksum;           // Note: 24bit add is slightly faster than 16-bit
    BYTE  ck_l;
    BYTE  ck_h;

    cp = (BYTE *)AT_FLASH_BASE;
    cksum = 0;
    while(cp < (BYTE *)(AT_FLASH_END-1)){
        cksum += *cp;
        cp++;
    }
    ck_l = *cp++;
    ck_h = *cp;
    cksum &= 0x00FFFF;

    printf(" Cksum: %04Xh  ", cksum);

    if( ((cksum & 0xFF)==ck_l) && ((cksum >> 8) == ck_h)) { /* checksum matches */
        printf("OK");
        return(1);
    }
    else{
        printf("BAD should be: %02X%02Xh", ck_h, ck_l);
        return(0);
    }
}

/*
|-------------------------------------------------------------------
|   AT_FLASH_SET_CKSUM() -  compute and store checksum bytes
|
|   This routine will compute and write the checksum bytes
|   to the last two locations of APP code space.  It assumes
|   that these bytes have not already been written.
|-------------------------------------------------------------------
*/
void AT_flash_set_cksum(void)
{
    BYTE * cp;              // pointer used for reading FLASH
    WORD cksum;

    cp = (BYTE *)AT_FLASH_BASE;
    cksum = 0;
    while(cp < (BYTE *)(AT_FLASH_END-1)){
        cksum += *cp;
        cp++;
        // show progress
        if(((int)cp & 0x0000FFFF) == 0x00000000)
            putchar('.');

    }

    // write 2 checksum bytes
    AT_flash_write(AT_FLASH_END-1, cksum & 0xFF);
    AT_flash_write(AT_FLASH_END, cksum>>8);

    printf("\nStored AT Flash cksum: %04Xh", cksum);

}



/*
|-------------------------------------------------------------------
|   AT_FLASH_CHK()  -  check for erased FLASH
|-------------------------------------------------------------------
*/
BYTE AT_flash_chk(void)
{
    BYTE *cp;              // pointer used for reading FLASH

    cp = (BYTE *)AT_FLASH_BASE;
    if( (*cp++ != 0xFF) || (*cp++ != 0xFF) || (*cp != 0xFF) )
        return(1);  /* code found */
    else
        return(0);  /* No code found */
}


/*
|-------------------------------------------------------------------
|   AT_FLASH_RUN_APP() - launch application code
|-------------------------------------------------------------------
*/
void AT_flash_run_app(void)
{
    void (*app)();                // function pointer declaration


    printf("\nLaunching AT Flash App @%06X...", AT_FLASH_BASE);
    wait_tx();    /* wait for all messages to be sent */
    DI();
    UART0_IER = 0;  /* disable interrupts */
    TMR2_IER = 0;
    app = (void *)AT_FLASH_BASE;    /* Where to jump..  */
    app();             /* see ya!!! */
}


/* end FLASH.C */




