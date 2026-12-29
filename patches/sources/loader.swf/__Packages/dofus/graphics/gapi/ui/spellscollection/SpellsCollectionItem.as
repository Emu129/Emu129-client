// Ligne de la liste de la collection : icône, nom, rareté, rangs et place du sort dans le deck.
class dofus.graphics.gapi.ui.spellscollection.SpellsCollectionItem extends ank.gapi.core.UIBasicComponent
{
   var _lblLevel;
   var _lblName;
   var _lblRarity;
   var _lblState;
   var _ldrIcon;
   var _mcList;
   var _mcRanks;
   var attachMovie;
   var createEmptyMovieClip;
   static var ICON_SIZE = 24;
   static var NAME_WIDTH = 170;
   static var RIGHT_X = 206;
   static var RIGHT_WIDTH = 140;
   static var RANK_SIZE = 7;
   static var RANK_GAP = 4;
   static var RANK_COLOR = 16736512;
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
      this.attachMovie("Loader","_ldrIcon",10,{_x:4,_y:3,scaleContent:true});
      this._ldrIcon.setSize(ICON_SIZE,ICON_SIZE);
      this.createLabel("_lblName",20,34,0,NAME_WIDTH,"BrownLeftMediumBoldLabel");
      this.createLabel("_lblRarity",30,34,14,NAME_WIDTH,"BrownLeftExtraSmallLabel");
      this.createLabel("_lblLevel",40,RIGHT_X,0,RIGHT_WIDTH,"BrownRightSmallLabel");
      this.createLabel("_lblState",50,RIGHT_X,14,RIGHT_WIDTH,"BrownRightExtraSmallLabel");
      this.createEmptyMovieClip("_mcRanks",60);
      this._mcRanks._y = 11;
      this._mcRanks._x = RIGHT_X;
   }
   function createLabel(sName, nDepth, nX, nY, nWidth, sStyle)
   {
      this.attachMovie("Label",sName,nDepth,{_x:nX,_y:nY,styleName:sStyle});
      this[sName].setSize(nWidth,16);
   }
   function setValue(bUsed, sSuggested, oItem)
   {
      this._mcRanks.clear();
      if(!bUsed)
      {
         if(this._lblName.text != undefined)
         {
            this._lblName.text = "";
            this._lblRarity.text = "";
            this._lblLevel.text = "";
            this._lblState.text = "";
            this._ldrIcon.contentPath = "";
         }
         return undefined;
      }
      var oApi = _global.API;
      this._ldrIcon.contentPath = oItem.spell.iconFile;
      this._lblName.text = oItem.name;
      this._lblRarity.text = oApi.lang.getText("TR2_RARITY_" + oItem.spell.category);
      this._lblLevel.text = oApi.lang.getText("LEVEL_SMALL") + " " + oItem.level;
      this._lblState.text = oApi.lang.getText(oItem.owned == undefined ? "SPELL_NOT_OWNED" : (oItem.isInDeck ? "SPELL_EQUIPED_CURRENT_DECK" : "SPELL_OWNED"));
      var nAlpha = oItem.owned == undefined ? UNKNOWN_ALPHA : 100;
      this._ldrIcon._alpha = nAlpha;
      this._lblName._alpha = nAlpha;
      this._lblRarity._alpha = nAlpha;
      this.drawRanks(oItem.owned == undefined ? 0 : oItem.owned.level,oItem.spell.maxLevel);
   }
   // Un carré par rang, plein quand il est atteint
   function drawRanks(nReached, nRanks)
   {
      var i = 0;
      while(i < nRanks)
      {
         var nX = i * (RANK_SIZE + RANK_GAP);
         this._mcRanks.lineStyle(1,RANK_COLOR,100);
         this._mcRanks.beginFill(RANK_COLOR,i < nReached ? 100 : 0);
         this._mcRanks.moveTo(nX,0);
         this._mcRanks.lineTo(nX + RANK_SIZE,0);
         this._mcRanks.lineTo(nX + RANK_SIZE,RANK_SIZE);
         this._mcRanks.lineTo(nX,RANK_SIZE);
         this._mcRanks.lineTo(nX,0);
         this._mcRanks.endFill();
         i = i + 1;
      }
   }
}
