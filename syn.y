%{
   int  nb_ligne=1;
   int col=1;
   char SauvIdf[20][20];
   int i=0;
   #include <stdbool.h>
    
%}

%union {
         int     entier;
         char*   str;
         double reel;
          bool booleen; 
}

%start programme

%token  <str> idf <str> chaine
%token  Mc_AND Mc_OR EXC CMP_P CMP_G CMP_PE CMP_GE EGAL DIFF ACC_O ACC_F PAR_O PAR_F PVG AFF DPT ADD VG SOUS MUL DIV CROV CRFM EG
%token Mc_MainPrgm Mc_Var Mc_BeginPg Mc_EndPg 
%token Mc_let <str>Mc_Int <str>Mc_Float Mc_if Mc_then Mc_else
%token Mc_do Mc_while Mc_for Mc_from Mc_step
%token Mc_input Mc_output Mc_define Mc_Const  Mc_to  <entier> taille
%token <entier> ESP <entier> EP <reel> RSP  <reel> RP  

%left Mc_OR
%left Mc_AND
%left EXC
%left CMP_P CMP_G CMP_PE  CMP_GE EGAL DIFF
%left  ADD  SOUS
%left MUL DIV




%nonassoc Mc_then
%nonassoc Mc_else

%type <entier > ent
%type <reel > ree 
%type < reel>  expressionRel  parentheseRel 
%type <str> identificateur
%type <entier>  expressionEnt  parentheseEnt
%type <booleen> expressionCRel  expressionCEnt
%type <booleen> expressionL expressionLC parentheseN
%type < reel >valeurR
%type < entier >valeurE
%type < entier > tailleTab
%type  <str> typee


%%


programme: Mc_MainPrgm idf PVG PartDec PartPro { printf(" Le programme est syntaxiquement correcte.\n"); YYACCEPT; }
;



PartDec:Mc_Var declarations
;

declarations :  declaration declarations
             | 
;

declaration: DEC_VAR | DEC_CONST
;

DEC_VAR: Mc_let  listeidf DPT typee PVG {
           if(i>0){
              int j;
              for( j=0;j<i;j++){
                 if (rechercheType(SauvIdf[j])==0) insererType(SauvIdf[j],$4);
                  else printf("Erreur Semantique: double declation de %s, a la ligne %d\n", SauvIdf[j], nb_ligne); 
                  }
                for( j=0;j<i;j++){
                     strcpy(SauvIdf[j], "");
                  }
                  i=0;}
                   } 
        | Mc_let   listeidf DPT CROV typee PVG tailleTab CRFM PVG { 

          if(i>0){
                int j;
                for( j=0;j<i;j++){
                 if (rechercheType(SauvIdf[j])==0){ insererType(SauvIdf[j],$5);
                                                    affectationTailleTableau(SauvIdf[j],$7);
                                                    int k=0;
                                                    int posEntite= recherche(SauvIdf[j]);
                                                    for(k=0;k<$7;k++){
                                                          char chaine[20];
                                                          sprintf(chaine, "%d",k);
                                                          insererIndex(SauvIdf[j], "IDF", $5,chaine,posEntite+1);
                                                          posEntite++;
                                                          }
                                                  }
                  else printf("Erreur Semantique: double declation de %s, a la ligne %d\n", SauvIdf[j], nb_ligne); 
                  }
                
               for( j=0;j<i;j++){
                     strcpy(SauvIdf[j],"");
                  }
                 i = 0;} 
             } 
; 

tailleTab:taille {$$=$1}| ESP {$$=$1} 
;

DEC_CONST: Mc_define Mc_Const   idf DPT Mc_Int  EG valeurE PVG { insereConst($3);
                                                                insererType($3,$5);
                                                               insererValeurInt($3,$7);
                                                             } 
                                                             
         |Mc_define Mc_Const   idf DPT  Mc_Float EG valeurR PVG { insereConst($3);
                                                             insererType($3,$5);
                                                             insererValeurFloat($3,$7);}
;
 
 
valeurR: RSP {$$=$1} |RP {$$=$1}
;
valeurE: ESP {$$=$1} | EP {$$=$1} 
;

listeidf: idf {if(i<20)
                 {strcpy(SauvIdf[i],$1);
                 i++;}

                
              }
        | listeidf VG idf {
            if(i<20){
                strcpy(SauvIdf[i],$3);
                i++;}
                
              }
;

typee : Mc_Int {$$=$1}
                  
     | Mc_Float {$$=$1}
;
PartPro: Mc_BeginPg ACC_O instructions ACC_F Mc_EndPg PVG 
;

instructions :  instruction instructions
             | 
;

instruction : affectation
            | condition
            | bouclefor
            | boucledo
            | LectureEcriture
            
;
affectation : idf AFF parentheseRel PVG{
  if(rechercheType($1)==0) {
     printf("Erreur semantique: %s variable non declare a la ligne %d\n",$1,nb_ligne);
     rechercher_desinserer($1,1);}
  else{
        if(VerifSiTab($1)!=-1){
          printf("erreur sémantique : vous essayé de traité un tableau %s  comme idf simple a la ligne %d colonne %d ",$1,nb_ligne,col);
          }
       if( rechercheTypeFloat($1)!=0){
     printf("Erreur semantique: %s type incompatible a la ligne %d\n",$1,nb_ligne);
   }
    else{if(verifConst($1)==0){
       printf("Erreur semantique: %s impossible de changer la valeur d'une constante a la ligne %d\n",$1,nb_ligne);
   }
   else{insererValeurFloat($1,$3);} }
    
   
   }
   
   
   
}
|idf AFF parentheseEnt PVG 
{
  if(rechercheType($1)==0) {
     printf("Erreur semantique: %s variable non declare a la ligne %d\n",$1,nb_ligne);
     rechercher_desinserer($1,1);}
  else{
        if(VerifSiTab($1)!=-1){
          printf("erreur sémantique : vous essayé de traité un tableau %s  comme idf simple a la ligne %d colonne %d ",$1,nb_ligne,col);
          }
       if( rechercheTypeInt($1)!=0){
     printf("Erreur semantique: %s type incompatible a la ligne %d\n",$1,nb_ligne);
   }
    else{if(verifConst($1)==0){
       printf("Erreur semantique: %s impossible de changer la valeur d'une constante a la ligne %d\n",$1,nb_ligne);
   }
   else{insererValeurInt($1,$3);} }
    
   
   }
}

|idf CROV expressionEnt  CRFM AFF parentheseEnt PVG 

{
  
  if (rechercheType($1)==0) {printf("Erreur semantique: %s variable non declare a la ligne %d\n",$1,nb_ligne);
                               rechercher_desinserer($1,1);}
  else{
    
      if(VerifSiTab($1)==-1){
        printf("erreur semantique : vous essaye de traite un idf simple %s  comme un tableau ala ligne %d colonne %d ",$1,nb_ligne,col);
       }
      else{
        int borneSup;
        borneSup= RecupTailleTab($1);
        if( $3 >=borneSup ){
          printf("erreur semantique : depassement de taille du tableau %s a la ligne %d colonne %d ",$1,nb_ligne,col);
          }
        else{if( rechercheTypeInt($1)!=0){
       printf("Erreur semantique: %s type incompatible a la ligne %d\n",$1,nb_ligne);}
      else{
       insererValeurIntTab($1,$6,$3); }
        }
        } 
        }
                    
   
   
}
|idf CROV expressionEnt  CRFM AFF parentheseRel PVG {
  
  if (rechercheType($1)==0) {printf("Erreur semantique: %s variable non declare a la ligne %d\n",$1,nb_ligne);
                               rechercher_desinserer($1,1);}
  else{
    
      if(VerifSiTab($1)==-1){
        printf("erreur semantique : vous essaye de traite un idf simple %s comme un tableau  ala ligne %d colonne %d ",$1,nb_ligne,col);
       }
      else{
        int borneSup;
        borneSup= RecupTailleTab($1);
        if( $3 >=borneSup ){
          printf("erreur semantique : depassement de taille du tableau %s a la ligne %d colonne %d ",$1,nb_ligne,col);
          }
        else{if(rechercheTypeFloat($1)!=0){
       printf("Erreur semantique: %s type incompatible a la ligne %d\n",$1,nb_ligne);}
      else{
       insererValeurFloatTab($1,$6,$3); }
        }
        } 
        }
                    
   
   
}

;

identificateur: idf {     
                              if(rechercheType($1)==0) {printf("Erreur semantique: %s variable non declare a la ligne %d\n",$1,nb_ligne);
                              rechercher_desinserer($1,1);}
                              else{
                                if(VerifSiTab($1)!=-1){
                                  printf("erreur semantique : vous essaye de traité un tableau %s  comme idf simple a la ligne %d colonne %d ",$1,nb_ligne,col);
                                }
                                }
                                $$ = $1;
}  
             

 | idf CROV expressionEnt  CRFM {     
                              if (rechercheType($1)==0) {printf("Erreur semantique: %s variable non declare a la ligne %d\n",$1,nb_ligne);
                               rechercher_desinserer($1,1);
                               
                              } 
                              else{
                                if(VerifSiTab($1)==-1){
                                  printf("erreur semantique : vous essaye de traite un idf simple %s comme un tableau  ala ligne %d colonne %d ",$1,nb_ligne,col);
                                }
                                else{
                                  int borneSup;
                                  borneSup= RecupTailleTab($1);
                                  if( $3 >=borneSup ){
                                    printf("erreur semantique : depassement de taille du tableau %s a la ligne %d colonne %d ",$1,nb_ligne,col);
                                  }

                                }
                              }
                               
                              $$ = $1;
}                

;
parentheseRel: PAR_O expressionRel PAR_F { $$ = $2;}| expressionRel  { $$ = $1;} 
;


expressionRel:  parentheseRel ADD  parentheseRel { $$ = $1 +$3; } 
| parentheseRel SOUS  parentheseRel { $$ = $1 -$3; }
| parentheseRel DIV  parentheseRel { if (($3)==0.0 || ($3)==+0.0 ||($3)==-0.0 ){
            printf("Erreur semantique: Division par 0 a la ligne %d\n",nb_ligne);
            }
            else{$$ = $1 / $3;} }
| parentheseRel MUL parentheseRel { $$ = $1 *$3; }
|ree { $$ = $1;}
 
 
;          
         
parentheseEnt: PAR_O expressionEnt PAR_F { $$ = $2;}| expressionEnt  { $$ = $1;} 
   
;


expressionEnt:  parentheseEnt ADD  parentheseEnt  { $$ = $1 +$3; } 
| parentheseEnt SOUS  parentheseEnt { $$ = $1 -$3; } 
| parentheseEnt DIV  parentheseEnt { 
            if (($3)==0 ){
          printf("Erreur semantique: Division par 0 a la ligne %d\n",nb_ligne);
            }
            else{$$ = $1 / $3;}} 
| parentheseEnt MUL parentheseEnt { $$ = $1 *$3; } 
|ent{ $$ = $1;}
;




ent: ESP { $$ = $1; }| EP{ $$ = $1; } | idf {
       
  if(rechercheType($1)==0) {
     printf("Erreur semantique: %s variable non declare a la ligne %d\n",$1,nb_ligne);
     rechercher_desinserer($1,1);}
  else{
        if(VerifSiTab($1)!=-1){
          printf("erreur sémantique : vous essayé de traité un tableau %s  comme idf simple a la ligne %d colonne %d ",$1,nb_ligne,col);
          }
       if( rechercheTypeInt($1)!=0){
     printf("Erreur semantique: %s type incompatible a la ligne %d\n",$1,nb_ligne);
   }
    
   else{if( rechercheValeur($1)==0){
                 $$ = retourneValeurInt($1);
               }
               else{printf("Erreur semantique:  valeur non affecter a %s a la ligne %d\n",$1,nb_ligne);}} 
    
   
   }
   }  
|idf CROV expressionEnt  CRFM{
  
  
  if (rechercheType($1)==0) {printf("Erreur semantique: %s variable non declare a la ligne %d\n",$1,nb_ligne);
                               rechercher_desinserer($1,1);}
  else{
    
      if(VerifSiTab($1)==-1){
        printf("erreur semantique : vous essaye de traite un idf simple %s comme un tableau   ala ligne %d colonne %d ",$1,nb_ligne,col);
       }
      else{
        int borneSup;
        borneSup= RecupTailleTab($1);
        if( $3 >=borneSup ){
          printf("erreur semantique : depassement de taille du tableau %s a la ligne %d colonne %d ",$1,nb_ligne,col);
          }
        else{if( rechercheTypeInt($1)!=0){
       printf("Erreur semantique: %s type incompatible a la ligne %d\n",$1,nb_ligne);}
      else{if(rechercheValeurTab($1,$3)==0){
       $$=retourneValeurIntTab($1,$3);} 
       else{printf("Erreur semantique:  valeur non affecter a %s a la ligne %d\n",$1,nb_ligne);}
       }
        }
        } 
        }
         
 }
;

ree: RSP { $$ = $1; } | RP  { $$ = $1; }| idf 
{
       
  if(rechercheType($1)==0) {
     printf("Erreur semantique: %s variable non declare a la ligne %d\n",$1,nb_ligne);
     rechercher_desinserer($1,1);}
  else{
        if(VerifSiTab($1)!=-1){
          printf("erreur sémantique : vous essayé de traité un tableau %s  comme idf simple a la ligne %d colonne %d ",$1,nb_ligne,col);
          }
       if( rechercheTypeFloat($1)!=0){
     printf("Erreur semantique: %s type incompatible a la ligne %d\n",$1,nb_ligne);
      }
    
   else{if( rechercheValeur($1)==0){
                 $$ = retourneValeurFloat($1);
               }
               else{printf("Erreur semantique:  valeur non affecter a %s a la ligne %d\n",$1,nb_ligne);}} 
    
   
   }
   }  

|idf CROV expressionEnt  CRFM{
  
  
  if (rechercheType($1)==0) {printf("Erreur semantique: %s variable non declare a la ligne %d\n",$1,nb_ligne);
                               rechercher_desinserer($1,1);}
  else{
    
      if(VerifSiTab($1)==-1){
        printf("erreur semantique : vous essaye de traite un idf simple %s comme un tableau  ala ligne %d colonne %d ",$1,nb_ligne,col);
       }
      else{
        int borneSup;
        borneSup= RecupTailleTab($1);
        if( $3 >=borneSup ){
          printf("erreur semantique : depassement de taille du tableau %s a la ligne %d colonne %d ",$1,nb_ligne,col);
          }
        else{if( rechercheTypeInt($1)!=0){
       printf("Erreur semantique: %s type incompatible a la ligne %d\n",$1,nb_ligne);}
      else{if(rechercheValeurTab($1,$3)==0){
       $$=retourneValeurFloatTab($1,$3);} 
       else{printf("Erreur semantique:  valeur non affecter a %s a la ligne %d\n",$1,nb_ligne);}
       }
        }
        } 
        }
         
 }       
       
       
       
   
;

 
 




condition: Mc_if PAR_O expressionLC PAR_F Mc_then ACC_O instructions ACC_F 
         | Mc_if PAR_O expressionLC PAR_F Mc_then ACC_O instructions ACC_F  Mc_else ACC_O instructions ACC_F
;


expressionLC:expressionCRel{$$ = $1 ;}| parentheseN {$$ = $1 ;}|expressionCEnt {$$ = $1 ;}
;


expressionCRel:parentheseRel CMP_G  parentheseRel  {$$ = ($1 > $3);}
|parentheseRel CMP_P  parentheseRel {$$ = ($1 < $3);}
|parentheseRel CMP_PE  parentheseRel {$$ = ($1 <= $3);}
|parentheseRel CMP_GE  parentheseRel  {$$ = ($1 >= $3);}
|parentheseRel DIFF  parentheseRel {$$ = ($1 != $3);}
|parentheseRel EGAL  parentheseRel  {$$ = ($1 == $3);}
;

expressionCEnt:parentheseEnt CMP_G  parentheseEnt{$$ = ($1 > $3);}
|parentheseEnt CMP_P  parentheseEnt {$$ = ($1 < $3);}
|parentheseEnt CMP_PE  parentheseEnt {$$ = ($1 <= $3);}
|parentheseEnt CMP_GE  parentheseEnt {$$ = ($1 >= $3);}
|parentheseEnt EGAL  parentheseEnt {$$ = ($1 == $3);}
|parentheseEnt DIFF  parentheseEnt {$$ = ($1 != $3);}
;
parentheseN:PAR_O expressionL PAR_F {$$ = $2 ;}
|expressionL {$$ = $1 ;}
;

expressionL: expressionLC Mc_AND  expressionLC {$$ = $1 && $3;}
| expressionLC Mc_OR expressionLC {$$ = $1 || $3;}
| EXC expressionLC {$$ = !$2 ;}

;
 


LectureEcriture: Mc_input PAR_O identificateur PAR_F PVG
                | Mc_output PAR_O chaine PAR_F PVG
                | Mc_output PAR_O chaine VG identificateur PAR_F PVG
                 
;
bouclefor :Mc_for idf Mc_from ESP Mc_to ESP Mc_step ESP ACC_O instructions ACC_F
;

boucledo: Mc_do  ACC_O instructions  ACC_F Mc_while PAR_O expressionLC PAR_F PVG
;


%%
main ()
{
   initialization();
   yyparse(); 
   afficher();
 }
yywrap ()
 {}
int yyerror ( char*  msg )  
{  extern char *yytext;
   printf ("Erreur Syntaxique  sur l'entite %s a ligne %d a colonne %d \n",yytext,nb_ligne,col);
    
    
    
    return 0;
}
