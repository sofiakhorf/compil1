%{
#include <stdio.h>
#include <stdlib.h> 
#include <string.h>
#include "TS.h"
#include "syn.tab.h"

extern YYSTYPE yylval;
extern int nb_ligne;
extern int col;

%}

lettreM [a-zA-Z]
lettre [a-z]
chiffre [0-9]
chiffre19 [1-9]
idf {lettreM}({lettre}|{chiffre})*(_({lettre}|{chiffre})+)*  
entier_parentheses \([+-]{chiffre19}{chiffre}*\)|"(+"{chiffre}\)|"(-"{chiffre}\)
entier_sans_parentheses {chiffre19}{chiffre}*|{chiffre}
reel_sans_parentheses {chiffre}+\.{chiffre}+ 
reel_parentheses \([+-]{chiffre}+\.{chiffre}+\)

chaine \"[^"]*\"     
cmt2 "{--".*"--}"



%%
{cmt2} {printf("commentaire plusieurs lignes:%s\n",yytext);
        col+=yyleng;}


"<!-"[^\n]*"-!>" {
    
    printf("commentaire sur une ligne : %s\n", yytext);
    col += yyleng;
}
"<!-"[^\n]* {
    
    printf("erreur lexicale : %s\n", yytext);
    col += yyleng;
}
"<" { printf("inferieur"); col++; rechercher(yytext,"Separateur",0,"",3); return CMP_P;}


{entier_parentheses} {
    int val;
    char temp[yyleng - 2];
    strncpy(temp, yytext + 1, yyleng - 2);
     
    temp[yyleng - 2] = '\0'; 

    val = atoi(temp);
    if (val >= -32768 && val <= 32768) {
        printf(" %s  ",yytext);
       yylval.entier=val; 
       return EP;
    } else {
        printf("Erreur: entier hors de la plage [-32768, 32768]: %s\n", yytext);
    }
    col += yyleng;
   }

{entier_sans_parentheses} {
    int val = atoi(yytext);
    if (val >= 0 && val <= 32768) {
        printf(" %ld ", val); 
        yylval.entier=val; 
        return ESP;}
    else {
        printf("Erreur: entier hors de la plage [0, 32768] ou bien c'est la taille d'un tableau: %s\n", yytext);
        int val = atoi(yytext);
        yylval.entier=val; 
        return taille;
    }
    col += yyleng;}


{reel_sans_parentheses} {printf("%s ",yytext); 
        col+=yyleng;
        yylval.reel=atof(yytext);
        return RSP;}

{reel_parentheses} {printf("%s ",yytext); 
        col+=yyleng;
       
       char temp[yyleng - 2];
       strncpy(temp, yytext + 1, yyleng - 2);
       yylval.reel=atof(temp);
        return RP;}


"MainPrgm" { printf("Mot cle MainPrgm \n"); rechercher(yytext,"Mot cle",0,"", 2); return Mc_MainPrgm;}
"Var" { printf("Mot cle Var\n"); rechercher(yytext,"Mot cle",0,"", 2); return Mc_Var;}
"BeginPg" { printf("Mot cle BeginPg \n"); rechercher(yytext,"Mot cle",0,"", 2); return Mc_BeginPg;}
"EndPg" { printf("Mot cle EndPg \n"); rechercher(yytext,"Mot cle",0,"", 2); return Mc_EndPg;}
"let" { printf("Mot cle let "); col+=3; rechercher(yytext,"Mot cle",0,"", 2); return Mc_let;}
"Int" { printf("Mot cle Int "); col+=3;  rechercher(yytext,"Mot cle",0,"", 2); yylval.str=strdup(yytext); return Mc_Int;}
"Float" { printf("Mot cle Float "); col+=5; rechercher(yytext,"Mot cle",0,"", 2); yylval.str=strdup(yytext); return Mc_Float;}
"if" { printf("Mot cle if "); col+=2; rechercher(yytext,"Mot cle",0,"", 2); return Mc_if;}
"then" { printf("Mot cle then "); col+=4;rechercher(yytext,"Mot cle",0,"", 2); return Mc_then;}
"else" { printf("Mot cle else "); col+=4; rechercher(yytext,"Mot cle",0,"", 2); return Mc_else;}
"do" { printf("Mot cle do "); col+=2; rechercher(yytext,"Mot cle",0,"", 2); return Mc_do;}
"while" { printf("Mot cle while "); col+=5; rechercher(yytext,"Mot cle",0,"", 2); return Mc_while;}
"for" { printf("Mot cle for "); col+=3;  rechercher(yytext,"Mot cle",0,"", 2); return Mc_for;}
"from" { printf("Mot cle from "); col+=4; rechercher(yytext,"Mot cle",0,"", 2); return Mc_from;}
"step" { printf("Mot cle step "); col+=4; rechercher(yytext,"Mot cle",0,"", 2); return Mc_step;}
"input" { printf("Mot cle input "); col+=5; rechercher(yytext,"Mot cle",0,"", 2); return Mc_input; }
"output" { printf("Mot cle output "); col+=6; rechercher(yytext,"Mot cle",0,"", 2); return Mc_output; }
"@define" { printf("Mot cle @define "); col+=7; rechercher(yytext,"Mot cle",0,"", 2);  return Mc_define; }
"Const" { printf("Mot cle Const"); col+=7; rechercher(yytext,"Mot cle",0,"", 2);  return Mc_Const; }
"AND" { printf("Mot cle AND"); col+=3; rechercher(yytext,"Mot cle",0,"", 2); return Mc_AND; }
"OR" { printf("Mot cle OR"); col+=2;  rechercher(yytext,"Mot cle",0,"", 2); return Mc_OR; }
"to" {
     printf("Mot cle to"); col+=2;  rechercher(yytext,"Mot cle",0,"", 2); return Mc_to;}
"!" {printf("negation"); col++; rechercher(yytext,"Separateur",0,"",3); return EXC;}

">" {printf("superieur "); col++; rechercher(yytext,"Separateur",0,"",3); return CMP_G ;}
"<=" {printf("inferieur_ou_egal "); col+=2; rechercher(yytext,"Separateur",0,"",3); return CMP_PE;}
">=" {printf("superieur_ou_egal "); col+=2; rechercher(yytext,"Separateur",0,"",3); return CMP_GE;}
"==" {printf("egal "); col+=2; rechercher(yytext,"Separateur",0,"",3); return EGAL;}
"!=" {printf("different "); col+=2; rechercher(yytext,"Separateur",0,"",3); return DIFF;}
"{" {printf("acolade_ouvrante\n"); rechercher(yytext,"Separateur",0,"",3); return ACC_O;}
"}" {printf("acolade_fermante\n"); rechercher(yytext,"Separateur",0,"",3); return ACC_F;}
"(" {printf("Parenthese_ouvrante"); rechercher(yytext,"Separateur",0,"",3); col++;  return PAR_O;}
")" {printf("Parenthese_fermante"); rechercher(yytext,"Separateur",0,"",3); col++;  return PAR_F;}
";" {printf("pvg\n"); rechercher(yytext,"Separateur",0,"",3); return PVG;}
":=" {printf("aff"); col+=2; rechercher(yytext,"Separateur",0,"",3); return AFF;}
":" {printf("deux_points\t"); rechercher(yytext,"Separateur",0,"",3); col++; return DPT;}
"+" {printf("add "); col++; rechercher(yytext,"Separateur",0,"",3); return ADD;}
"," {printf("virgule\t"); col++; rechercher(yytext,"Separateur",0,"",3); return VG;}
"-" {printf("sous"); col++; rechercher(yytext,"Separateur",0,"",3); return SOUS;}
"*" {printf("mul"); col++; rechercher(yytext,"Separateur",0,"",3); return MUL;}
"/" {printf("div"); col++; rechercher(yytext,"Separateur",0,"",3);  return DIV;}
"[" {printf("crochet_ouvrant" ); col++; rechercher(yytext,"Separateur",0,"",3); return CROV;}
"]" {printf("crochet_fermant" ); col++; rechercher(yytext,"Separateur",0,"",3); return CRFM;}
"=" {printf("egale" ); col++; rechercher(yytext,"Separateur",0,"",3); return EG;}

{idf} {
    if(yyleng<=14) {
        printf ("%s  ",yytext);
        yylval.str=strdup(yytext); 
        rechercher(yytext,"IDF","","",1); 
        col+=yyleng;
        return idf;
    } else {
        printf("erreur lexicale : le IDF depasse 14 caracteres \n");
        col+=yyleng;
    }
     
     
    
}


{chaine} {printf("chaine:%s ",yytext); col+=yyleng;
           yylval.str=strdup(yytext);
            return chaine;} 


[ \t] {col += yyleng;}    
\n {nb_ligne++;
     col=1;} 

.  {printf("\n-erreur lexicale sur l'entite %s a la ligne %d a la colonne %d.\n", yytext,nb_ligne,col); col+=yyleng;}

%%