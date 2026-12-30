// Ligne de la collection : deux cartes de sorts. Une carte montre l'icône, le nom, le niveau, le rang atteint, une étoile
// par degré de rareté, l'origine, et si le joueur connaît le sort ou l'a mis dans son deck, avec les dessins du Retro.
class dofus.graphics.gapi.ui.spellscollection.SpellsCollectionItem extends ank.gapi.core.UIBasicComponent
{
   var _mcList;
   var createEmptyMovieClip;
   var drawRoundRect;
   static var HEIGHT = 39;
   static var CARD_STEP = 119;
   static var CARD_WIDTH = 114;
   static var CARD_Y = 9;
   static var CARD_HEIGHT = 28;
   static var ICON_SIZE = 24;
   static var TEXT_X = 28;
   static var RANK_X = 34;
   static var RANK_STEP = 19;
   static var RANK_WIDTH = 16;
   static var MARK_X = 99;
   static var MARK_SIZE = 11;
   static var STARS_X = 63;
   static var NAME_SCALE = 85;
   static var ORIGIN_SIZE = 10;
   static var ORIGINS = {o1:"SpellAcquireDrop",o3:"SpellAcquireUnknown"};
   // La marque en haut à droite : dans le deck, connu, ou pas encore
   static var IN_DECK = "UI_BannerSpellIcon";
   static var KNOWN = "SpellFullInfosViewerTrue";
   static var MISSING = "SpellFullInfosViewerFalse";
   static var COMMON = 11;
   static var PAPER = 15854554;
   static var INK = 5327420;
   static var ORANGE = 16736512;
   function SpellsCollectionItem()
   {
      super();
   }
   function set list(mcList)
   {
      this._mcList = mcList;
   }
   function init()
   {
      super.init(false);
   }
   function createChildren()
   {
      this.createCard("_mcLeft",10,0);
      this.createCard("_mcRight",20,CARD_STEP);
   }
   function createCard(sName, nDepth, nX)
   {
      var mcCard = this.createEmptyMovieClip(sName,nDepth);
      mcCard._x = nX;
      mcCard.createEmptyMovieClip("_mcBack",1);
      mcCard.attachMovie("Loader","_ldrIcon",2,{_x:2,_y:CARD_Y + 2,scaleContent:true});
      mcCard._ldrIcon.setSize(ICON_SIZE,ICON_SIZE);
      // Le nom peut prendre deux lignes : en petit, il laisse la place du niveau
      mcCard.attachMovie("Label","_lblName",3,{_x:TEXT_X,_y:CARD_Y - 3,styleName:"BrownLeftVerySmallBoldLabel",multiline:true,wordWrap:true});
      mcCard._lblName.setSize((CARD_WIDTH - TEXT_X) * 100 / NAME_SCALE,30);
      mcCard._lblName._xscale = mcCard._lblName._yscale = NAME_SCALE;
      this.createLabel(mcCard,"_lblLevel",4,TEXT_X,CARD_Y + 15,50,"BrownLeftExtraSmallLabel");
      mcCard._lblLevel._xscale = mcCard._lblLevel._yscale = NAME_SCALE;
      mcCard.attachMovie("SpellRarity","_mcRarity",9,{_x:STARS_X,_y:CARD_Y + 21});
      var i = 1;
      while(i <= 3)
      {
         this.createLabel(mcCard,"_lblRank" + i,4 + i,RANK_X + (i - 1) * RANK_STEP,-3,RANK_WIDTH,"WhiteCenterVerySmallLabel");
         i = i + 1;
      }
   }
   function createLabel(mcCard, sName, nDepth, nX, nY, nWidth, sStyle)
   {
      mcCard.attachMovie("Label",sName,nDepth,{_x:nX,_y:nY,styleName:sStyle});
      mcCard[sName].setSize(nWidth,16);
   }
   function setValue(bUsed, sSuggested, oItem)
   {
      this.showCard(this["_mcLeft"],bUsed ? oItem.left : undefined);
      this.showCard(this["_mcRight"],bUsed ? oItem.right : undefined);
   }
   function showCard(mcCard, oEntry)
   {
      mcCard._mcBack.clear();
      mcCard._visible = oEntry != undefined;
      if(oEntry == undefined)
      {
         return undefined;
      }
      var bOwned = oEntry.owned != undefined;
      var mcBack = mcCard._mcBack;
      this.drawRoundRect(mcBack,0,CARD_Y,CARD_WIDTH,CARD_HEIGHT,1,PAPER,100);
      this.drawRoundRect(mcBack,MARK_X - 3,0,CARD_WIDTH - MARK_X + 3,CARD_Y,1,PAPER,100);
      mcCard._ldrIcon.contentPath = oEntry.spell.iconFile;
      mcCard._lblName.text = oEntry.name;
      mcCard._lblLevel.text = _global.API.lang.getText("LEVEL_SMALL") + " " + oEntry.level;
      this.showRanks(mcCard,bOwned ? oEntry.owned.level : 0,oEntry.spell.maxLevel);
      mcCard._mcRarity.gotoAndStop(oEntry.spell.category - COMMON + 1);
      this.showPicture(mcCard,"_mcOrigin",20,ORIGINS["o" + oEntry.spell.origin],MARK_X + 1,CARD_Y + 15);
      this.showPicture(mcCard,"_mcMark",21,oEntry.isInDeck ? IN_DECK : (bOwned ? KNOWN : MISSING),MARK_X + 1,0);
   }
   // Un onglet par rang ; celui du joueur est orange
   function showRanks(mcCard, nReached, nRanks)
   {
      var i = 1;
      while(i <= 3)
      {
         var bExists = i <= nRanks;
         if(bExists)
         {
            this.drawRoundRect(mcCard._mcBack,RANK_X + (i - 1) * RANK_STEP,0,RANK_WIDTH,CARD_Y,1,i == nReached ? ORANGE : INK,100);
         }
         mcCard["_lblRank" + i].text = bExists ? i : "";
         i = i + 1;
      }
   }
   // Remplace un petit dessin de la carte, seulement s'il change : la liste réutilise ses lignes
   function showPicture(mcCard, sName, nDepth, sLinkage, nX, nY)
   {
      if(mcCard[sName] != undefined && mcCard[sName].linkage == sLinkage)
      {
         return undefined;
      }
      mcCard[sName].removeMovieClip();
      if(sLinkage != undefined)
      {
         mcCard.attachMovie(sLinkage,sName,nDepth,{linkage:sLinkage});
         dofus.graphics.gapi.ui.SeasonProgress.fitPicture(mcCard[sName],MARK_SIZE);
         mcCard[sName]._x += nX;
         mcCard[sName]._y += nY;
      }
   }
}
