/****************CREATION DE LA TABLE DES SYMBOLES ******************/
/***Step 1: Definition des structures de données ***/
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdbool.h>

//Structure des TS- 
/*Dans ce TP, nous distinguons 3 types de TS: 
- TS pour les IDFs & CSTs
- TS des mots clés 
- TS des séparateurs. */
typedef struct
{
   int state;
   char name[20];
   char code[20];
   char type[20];
   char val[20];
   char tailleTableau[20];
   char index[20];
   

 } TypeTS;

typedef struct
{ 
   int state; 
   char name[20];
   char type[20];
} TypeSM;

TypeTS TS[200];
TypeSM tabS[50],tabM[50];
int cpt, cpts, cptm;
/*1- initialisation de l'état des cases de la TS ***/
/*0: la case est libre  
  1: la case est occupée
  */
void initialization()
{
  int i;
  for (i=0;i<200;i++) {TS[i].state=0;
  }

  for (i=0;i<50;i++)
    {
      tabS[i].state=0;
      tabM[i].state=0;
    }
  cpt=0; cpts=0; cptm=0;  
}

/* 2- Fonction d'insertion des entités lexicales dans la TS ***/

void inserer (char entite[], char code[],char type[],char val[],int i, int y,char index[])
{
  switch (y)
 { 
   case 1: /*insertion dans la table des IDF et CONST*/
       TS[i].state=1;
       strcpy(TS[i].name,entite);
       strcpy(TS[i].code,code);
	     strcpy(TS[i].type,type);
	     strcpy(TS[i].val,val);
       strcpy(TS[i].index,index);
       
       cpt++;
	   break;

   case 2:/*insertion dans la table des mots clés*/
       tabM[i].state=1;
       strcpy(tabM[i].name,entite);
       strcpy(tabM[i].type,code);
       cptm++;
       break; 
    
   case 3:/*insertion dans la table des séparateurs*/
      tabS[i].state=1;
      strcpy(tabS[i].name,entite);
      strcpy(tabS[i].type,code);
      cpts++;
      break;
 }
}

/* Fonction Rechercher: permet de verifier  si l'entité existe dèja dans la table des symboles */
void rechercher (char entite[], char code[],char type[],char val[],int y)	
{

int j,i;

switch(y) 
  {
   case 1: 
        for (i=0;((i<200)&&(TS[i].state==1))&&(strcmp(entite,TS[i].name)!=0);i++); 
        if(i<200 && strcmp(entite,TS[i].name)!=0)
        { inserer(entite,code,type,val,i,1,""); 
        }
        break;

   case 2: //table des mots clés
       
       for (i=0;((i<50)&&(tabM[i].state==1))&&(strcmp(entite,tabM[i].name)!=0);i++); 
       if(i<50 && strcmp(entite,tabM[i].name)!=0)
          inserer(entite,code,type,val,i,2,"");
        
        break; 
    
   case 3: //Table des séparateurs
        for (i=0;((i<50)&&(tabS[i].state==1))&&(strcmp(entite,tabS[i].name)!=0);i++); 
        if(i<50 && strcmp(entite,tabS[i].name)!=0)
         inserer(entite,code,type,val,i,3,"");
        else
   	       
        break;
  }
}
void deinserer (char entite[],int i, int y)
{
  switch (y)
 { 
   case 1: 
       TS[i].state=0;
       strcpy(TS[i].name," ");
       strcpy(TS[i].code," ");
	     strcpy(TS[i].type," ");
	     strcpy(TS[i].val," ");
       cpt--;
	   break;

   case 2:
       tabM[i].state=0;
       strcpy(tabM[i].name," ");
       strcpy(tabM[i].type," ");
       cptm--;
       break; 
    
   case 3:
      tabS[i].state=0;
      strcpy(tabS[i].name," ");
      strcpy(tabS[i].type," ");
      cpts--;
      break;
 }
}

bool  rechercher_desinserer (char entite[],int y)	
{

int j,i;

switch(y) 
  {
   case 1: 
        for (i=0;((i<200)&&(TS[i].state==1))&&(strcmp(entite,TS[i].name)!=0);i++); 
        if(i<200 && strcmp(entite,TS[i].name)==0)
        { deinserer(entite,i,1); 
          return true;
        }else {
        return false;}
      break;

   case 2: //table des mots clés
       
       for (i=0;((i<50)&&(tabM[i].state==1))&&(strcmp(entite,tabM[i].name)!=0);i++); 
       if(i<50 && strcmp(entite,tabM[i].name)==0){
          deinserer(entite,i,2);
        return true;}
        else
          
           return false;
        break; 
    
   case 3: //Table des séparateurs
        for (i=0;((i<50)&&(tabS[i].state==1))&&(strcmp(entite,tabS[i].name)!=0);i++); 
        if(i<50 && strcmp(entite,tabS[i].name)==0){
         deinserer(entite,i,3);
        return true;}
        else{
   	       
          return false;}
        break;
  }
}
/*Fonction d'affichage de la TS */

void afficher()
{int i;

printf("/***************Table des symboles IDF*************/\n");
printf("________________________________________________________________________________________\n");
printf("\t| Nom_Entite |  Code_Entite | Type_Entite | Val_Entite | taille Tableau| index \n");
printf("________________________________________________________________________________________\n");
  
for(i=0;i<cpt;i++)
{	
    if(TS[i].state==1)
      { 
        printf("\t|%11s |%12s | %12s | %12s| %12s| %12s\n",TS[i].name,TS[i].code,TS[i].type,TS[i].val,TS[i].tailleTableau,TS[i].index);
         
      }
}
printf("\n/***************Table des symboles mots cles*************/\n");
printf("_____________________________________\n");
printf("\t| NomEntite |  CodeEntite | \n");
printf("_____________________________________\n");
  
for(i=0;i<cptm;i++){
    if(tabM[i].state==1)
      { 
        printf("\t|%10s |%12s | \n",tabM[i].name, tabM[i].type);
               
      }
    }
printf("\n/***************Table des symboles separateurs*************/\n");

printf("_____________________________________\n");
printf("\t| NomEntite |  CodeEntite | \n");
printf("_____________________________________\n");
  
for(i=0;i<cpts;i++){
    if(tabS[i].state==1)
      { 
        printf("\t|%10s |%12s | \n",tabS[i].name,tabS[i].type );
        
      }

   }
}

int recherche(char entite[])
{  int i = 0;
  while (i < cpt)
  {
    if (strcmp(entite, TS[i].name) == 0)
        return i;
    i++;
  }

  return -1;
  
  
}

void insererType(char entite[], char type[])
{
    int posEntite=recherche(entite);
    if (posEntite!=-1) // si l'entité existe dans la TS
    { 
        strcpy(TS[posEntite].type,type);
        printf("lentite est %s son type est %s\n",TS[posEntite].name,TS[posEntite].type);
    }
}

int rechercheType(char entite[])
{
    int posEntite=recherche(entite);
    if(posEntite != -1  && strcmp( TS[posEntite].type,"")==0) return 0; // l'entité n'est pas encore déclarée
    else return -1; // elle est déclarée
}

int rechercheTypeInt(char entite[])
{
    int posEntite=recherche(entite);
    if(strcmp(TS[posEntite].type,"Int")==0) return 0; 
    else return -1; 
}

int rechercheValeur(char entite[])
{
    int posEntite=recherche(entite);
    if(strcmp(TS[posEntite].val,"")!=0) return 0; 
    else return -1; 
}
int retourneValeurInt(char entite[])
{
    int posEntite=recherche(entite);
    if(posEntite!=-1) return atoi(TS[posEntite].val); 
    else return -1; 
}

int rechercheTypeFloat(char entite[])
{
    int posEntite=recherche(entite);
    if(strcmp(TS[posEntite].type,"Float")==0) return 0; 
    else return -1; 
}

double retourneValeurFloat(char entite[])
{
    int posEntite=recherche(entite);
    if(posEntite!=-1) return atof(TS[posEntite].val); 
    else return -1; 
}

int rechercheVal(char entite[])
{
    int posEntite=recherche(entite);
    if(posEntite != -1  && strcmp( TS[posEntite].val,"")==0) return 0; // l'entité n'est pas encore déclarée
    else return -1; // elle est déclarée
}
void insereConst(char entite[]){
  int posEntite=recherche(entite);
  if(posEntite != -1){
    strcpy(TS[posEntite].code,"Const");
    
  }
  
}
int verifConst(char entite[]){
  int posEntite=recherche(entite);
  if(strcmp(TS[posEntite].code,"Const")==0) return 0; 
    else return -1; 
}

void insererValeurInt(char entite[] , int val){
  int posEntite=recherche(entite);
  char chaine[20];
  sprintf(chaine, "%d", val);
  strcpy(TS[posEntite].val,chaine); 
    
}
void insererValeurFloat (char entite[] ,double val){
  int posEntite=recherche(entite);
  char chaine[20];
  snprintf(chaine, sizeof(chaine), "%.6f",val);
  strcpy(TS[posEntite].val, chaine);
        
}    

void affectationTailleTableau(char entite [],int taille){
  int posEntite= recherche(entite);
  char chaine[20];
  sprintf(chaine, "%d", taille);
  if(posEntite!=-1)
   strcpy(TS[posEntite].tailleTableau,chaine);

}


void insererIndex(char entite[], char code[],char type[],char index[],int position){
  
  if(position!=0)
    inserer ( entite,code,type," ",position,1,index);
    
}

int RecupTailleTab(char entite[]){
  int posEntite=recherche(entite);
  if(posEntite!=-1) return atof(TS[posEntite].tailleTableau); 
    else return -1;
}

int VerifSiTab(char entite[]){
int posEntite=recherche(entite);
if(strcmp(TS[posEntite].tailleTableau,"")==0) return -1;
else return 0;
}

void insererValeurIntTab(char entite[] , int val,int index){
  int posEntite=recherche(entite);
  posEntite=posEntite+index+1;
  char chaine[20];
  sprintf(chaine, "%d", val);
  strcpy(TS[posEntite].val,chaine); 
    
}

void insererValeurFloatTab (char entite[] ,double val,int index){
  int posEntite=recherche(entite);
  posEntite=posEntite+index+1;
  char chaine[20];
  snprintf(chaine, sizeof(chaine), "%.6f",val);
  strcpy(TS[posEntite].val, chaine);
        
} 


int retourneValeurIntTab(char entite[],int index)
{
    int posEntite=recherche(entite);
    posEntite=posEntite+index+1;
    if(posEntite!=0) return atoi(TS[posEntite].val); 
    else return -1; 
}

double retourneValeurFloatTab(char entite[],int index)
{
    int posEntite=recherche(entite);
    posEntite=posEntite+index+1;
    if(posEntite!=-0) return atof(TS[posEntite].val); 
    else return -1; 
}
int rechercheValeurTab(char entite[],int index)
{
    int posEntite=recherche(entite);
    posEntite=posEntite+index+1;
    if(strcmp(TS[posEntite].val,"")!=0) return 0; 
    else return -1; 
}