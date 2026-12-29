// Ligne de la collection : deux cartes de sorts. Une carte montre l'icône, le nom, le niveau, le rang atteint, une étoile
// par degré de rareté, l'origine, et une marque si le joueur connaît le sort ou l'a mis dans son deck.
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
   static var STAR_RADIUS = 4;
   static var STAR_STEP = 9;
   static var STARS_END = 94;
   static var ONE_LINE_LENGTH = 14;
   static var LONG_NAME_SCALE = 85;
   static var ORIGIN_SIZE = 10;
   static var ORIGINS = {o1:"DeadHead",o3:"QuestionMark"};
   static var COMMON = 11;
   static var PAPER = 15854554;
   static var INK = 5327420;
   static var ORANGE = 16736512;
   static var GOLD = 16096779;
   static var KNOWN = 3917850;
   static var UNKNOWN_ALPHA = 45;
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
      this.createLabel(mcCard,"_lblName",3,TEXT_X,CARD_Y - 1,CARD_WIDTH - TEXT_X,"BrownLeftVerySmallBoldLabel");
      mcCard.attachMovie("Label","_lblLongName",8,{_x:TEXT_X,_y:CARD_Y - 3,styleName:"BrownLeftVerySmallBoldLabel",multiline:true,wordWrap:true});
      mcCard._lblLongName.setSize((CARD_WIDTH - TEXT_X) * 100 / LONG_NAME_SCALE,30);
      mcCard._lblLongName._xscale = mcCard._lblLongName._yscale = LONG_NAME_SCALE;
      this.createLabel(mcCard,"_lblLevel",4,TEXT_X,CARD_Y + 13,50,"BrownLeftExtraSmallLabel");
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
      mcCard._ldrIcon._alpha = mcCard._lblName._alpha = mcCard._lblLongName._alpha = bOwned ? 100 : UNKNOWN_ALPHA;
      // Un nom trop long pour une ligne en prend deux, et le niveau descend un peu
      var bLong = oEntry.name.length > ONE_LINE_LENGTH;
      mcCard._lblName.text = bLong ? "" : oEntry.name;
      mcCard._lblLongName.text = bLong ? oEntry.name : "";
      mcCard._lblLevel._y = CARD_Y + (bLong ? 15 : 13);
      mcCard._lblLevel.text = _global.API.lang.getText("LEVEL_SMALL") + " " + oEntry.level;
      this.showRanks(mcCard,bOwned ? oEntry.owned.level : 0,oEntry.spell.maxLevel);
      var nStars = oEntry.spell.category - COMMON + 1;
      var i = 0;
      while(i < nStars)
      {
         this.drawStar(mcBack,STARS_END - i * STAR_STEP,CARD_Y + 21,STAR_RADIUS,GOLD);
         i = i + 1;
      }
      this.showOrigin(mcCard,oEntry.spell.origin);
      if(oEntry.isInDeck)
      {
         this.drawWand(mcBack);
      }
      else if(bOwned)
      {
         this.drawCheck(mcBack);
      }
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
   function showOrigin(mcCard, nOrigin)
   {
      var sIcon = ORIGINS["o" + nOrigin];
      if(mcCard._mcOrigin != undefined && mcCard._sOrigin == sIcon)
      {
         return undefined;
      }
      mcCard._sOrigin = sIcon;
      mcCard._mcOrigin.removeMovieClip();
      if(sIcon != undefined)
      {
         mcCard.attachMovie(sIcon,"_mcOrigin",20);
         dofus.graphics.gapi.ui.SeasonProgress.fitPicture(mcCard._mcOrigin,ORIGIN_SIZE);
         mcCard._mcOrigin._x += MARK_X + 2;
         mcCard._mcOrigin._y += CARD_Y + 16;
      }
   }
   function drawStar(mc, nX, nY, nRadius, nColor)
   {
      mc.lineStyle(0.5,INK,60);
      mc.beginFill(nColor,100);
      mc.moveTo(nX,nY - nRadius);
      var i = 1;
      while(i <= 10)
      {
         var nPoint = i % 2 == 0 ? nRadius : nRadius * 0.45;
         mc.lineTo(nX + nPoint * Math.sin(Math.PI * i / 5),nY - nPoint * Math.cos(Math.PI * i / 5));
         i = i + 1;
      }
      mc.endFill();
      mc.lineStyle();
   }
   function drawCheck(mc)
   {
      mc.lineStyle(2.5,KNOWN,100);
      mc.moveTo(MARK_X + 2,5);
      mc.lineTo(MARK_X + 5,9);
      mc.lineTo(MARK_X + 11,1);
      mc.lineStyle();
   }
   function drawWand(mc)
   {
      mc.lineStyle(2,INK,100);
      mc.moveTo(MARK_X + 1,11);
      mc.lineTo(MARK_X + 7,5);
      mc.lineStyle();
      this.drawStar(mc,MARK_X + 8,5,5,GOLD);
   }
}
