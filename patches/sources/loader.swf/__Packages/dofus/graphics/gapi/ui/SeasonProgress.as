// La fenêtre d'une saison Temporis (EMU129-308), d'après celle de Dofus Retro : le personnage en haut, puis un onglet par
// sujet. Le serveur dit où en est le joueur ; les textes et les décors viennent de la saison.
class dofus.graphics.gapi.ui.SeasonProgress extends dofus.graphics.gapi.core.DofusAdvancedComponent
{
   var _btnClose;
   var _ctrAlignment;
   var _ldrBreed;
   var _mcTab;
   var _sTab;
   var _svCharacter;
   var _winBackground;
   var addToQueue;
   var api;
   var attachMovie;
   var createEmptyMovieClip;
   var drawRoundRect;
   var gapi;
   var getNextHighestDepth;
   var unloadThis;
   static var CLASS_NAME = "SeasonProgress";
   static var ART_PATH = "clips/seasons/";
   // Les onglets de chaque saison
   static var TABS = {episode2:["General","Tower","Rules"]};
   static var DEFAULT_TABS = ["General","Rules"];
   static var X = 183;
   static var Y = 14;
   static var WIDTH = 550;
   static var HEIGHT = 412;
   static var CONTENT_X = 195;
   static var CONTENT_Y = 148;
   static var CONTENT_WIDTH = 530;
   static var CONTENT_HEIGHT = 262;
   static var TAB_Y = 108;
   static var TAB_WIDTH = 110;
   static var TAB_HEIGHT = 20;
   static var STRIP_COLOR = 9471081;
   static var HEADER_Y = 50;
   // Celui de la dernière ouverture
   static var _sLastTab;
   function SeasonProgress()
   {
      super();
   }
   function init()
   {
      super.init(false,CLASS_NAME);
   }
   function destroy()
   {
      this.gapi.hideTooltip();
   }
   function callClose()
   {
      this.unloadThis();
      return true;
   }
   // Le dossier des décors de la saison
   static function getArt(oApi, sName)
   {
      return ART_PATH + oApi.datacenter.Player.SeasonProgress.episode + "/" + sName + ".swf";
   }
   // Les dessins n'ont pas tous leur origine en haut à gauche : on les réduit et on les centre d'après leurs vraies limites
   static function fitPicture(mcPicture, nSize)
   {
      mcPicture._xscale = mcPicture._yscale = 100;
      var oBounds = mcPicture.getBounds(mcPicture);
      var nWidth = oBounds.xMax - oBounds.xMin;
      var nHeight = oBounds.yMax - oBounds.yMin;
      if(!(nWidth > 0) || !(nHeight > 0))
      {
         return undefined;
      }
      var nScale = Math.min(nSize / nWidth,nSize / nHeight);
      mcPicture._xscale = mcPicture._yscale = nScale * 100;
      mcPicture._x = (nSize - nWidth * nScale) / 2 - oBounds.xMin * nScale;
      mcPicture._y = (nSize - nHeight * nScale) / 2 - oBounds.yMin * nScale;
   }
   function createChildren()
   {
      this.attachMovie("Window","_winBackground",this.getNextHighestDepth(),{_x:X,_y:Y,styleName:"LightBrownPanelWindow",contentPath:"none",centerScreen:false,interceptMouseEvent:true});
      this._winBackground.setSize(WIDTH,HEIGHT);
      this.attachMovie("Button","_btnClose",this.getNextHighestDepth(),{_x:X + WIDTH - 24,_y:Y + 4,styleName:"OrangeButton",backgroundDown:"ButtonCloseDown",backgroundUp:"ButtonCloseUp"});
      this._btnClose.setSize(16,16);
      this._btnClose.addEventListener("click",this);
      this.createHeader();
      this.createTabs();
      this.addToQueue({object:this,method:this.start});
   }
   function createHeader()
   {
      this.attachMovie("Loader","_ldrBreed",this.getNextHighestDepth(),{_x:CONTENT_X,_y:HEADER_Y,scaleContent:true});
      this._ldrBreed.setSize(40,40);
      this.attachMovie("SpriteViewer","_svCharacter",this.getNextHighestDepth(),{_x:CONTENT_X + 46,_y:HEADER_Y - 20,enableBlur:false,allowAnimations:false,noDelay:true,useSingleLoader:true,zoom:200});
      this._svCharacter._xscale = this._svCharacter._yscale = 55;
      this.createLabel("_lblName",CONTENT_X + 128,HEADER_Y + 2,"BrownLeftMediumBoldLabel");
      this.createLabel("_lblLevel",CONTENT_X + 128,HEADER_Y + 22,"BrownLeftMediumLabel");
      this.attachMovie("Container","_ctrAlignment",this.getNextHighestDepth(),{_x:CONTENT_X + 280,_y:HEADER_Y,backgroundRenderer:"UI_StatsJobContainerBackground",dragAndDrop:false,styleName:"none",margin:2,enabled:true});
      this._ctrAlignment.setSize(40,40);
      this.createLabel("_lblAlignment",CONTENT_X + 332,HEADER_Y + 2,"BrownLeftMediumBoldLabel");
      this.createLabel("_lblRank",CONTENT_X + 332,HEADER_Y + 22,"BrownLeftMediumLabel");
   }
   function createLabel(sName, nX, nY, sStyle)
   {
      this.attachMovie("Label",sName,this.getNextHighestDepth(),{_x:nX,_y:nY,styleName:sStyle});
      this[sName].setSize(190,18);
   }
   function getTabs()
   {
      var aTabs = TABS["episode" + this.api.datacenter.Player.SeasonProgress.episode];
      return aTabs == undefined ? DEFAULT_TABS : aTabs;
   }
   function createTabs()
   {
      var mcStrip = this.createEmptyMovieClip("_mcStrip",this.getNextHighestDepth());
      this.drawRoundRect(mcStrip,CONTENT_X,TAB_Y + TAB_HEIGHT,CONTENT_WIDTH,CONTENT_Y - TAB_Y - TAB_HEIGHT,0,STRIP_COLOR,100);
      var aTabs = this.getTabs();
      var i = 0;
      while(i < aTabs.length)
      {
         var sName = "_btnTab" + aTabs[i];
         this.attachMovie("Button",sName,this.getNextHighestDepth(),{_x:CONTENT_X + i * TAB_WIDTH,_y:TAB_Y,styleName:"MiddleBrownTabButton",backgroundUp:"ButtonTabUp",backgroundDown:"ButtonTabDown",toggle:true,selected:true,label:""});
         this[sName].setSize(TAB_WIDTH,TAB_HEIGHT);
         this[sName].addEventListener("click",this);
         i = i + 1;
      }
   }
   function start()
   {
      var oPlayer = this.api.datacenter.Player;
      var oLang = this.api.lang;
      this._winBackground.title = oLang.getText("TEMPORIS_" + oPlayer.SeasonProgress.episode + "_TITLE");
      this["_lblName"].text = oPlayer.Name;
      this["_lblLevel"].text = oLang.getText("LEVEL") + " " + oPlayer.Level;
      this["_lblAlignment"].text = oPlayer.alignment.name;
      this["_lblRank"].text = oPlayer.rank.value > 0 ? oLang.getRankLongName(oPlayer.alignment.index,oPlayer.rank.value) : "-";
      this._ctrAlignment.contentPath = oPlayer.alignment.iconFile;
      this._ldrBreed.contentPath = dofus.Constants.BREEDS_SYMBOL_PATH + oPlayer.Guild + ".swf";
      this.showCharacter();
      var aTabs = this.getTabs();
      var i = 0;
      var sTab = aTabs[0];
      while(i < aTabs.length)
      {
         this["_btnTab" + aTabs[i]].label = oLang.getText("TEMPORIS_TAB_" + aTabs[i].toUpperCase());
         sTab = aTabs[i] == _sLastTab ? _sLastTab : sTab;
         i = i + 1;
      }
      this.showTab(sTab);
   }
   function showCharacter()
   {
      var oPlayer = this.api.datacenter.Player.data;
      var oSprite = new ank.battlefield.datacenter.Sprite("viewer",ank.battlefield.mc.Sprite,oPlayer.gfxFile,undefined,5);
      oSprite.color1 = oPlayer.color1;
      oSprite.color2 = oPlayer.color2;
      oSprite.color3 = oPlayer.color3;
      oSprite.accessories = oPlayer.accessories;
      this._svCharacter.spriteAnims = ["StaticF"];
      this._svCharacter.spriteData = oSprite;
   }
   // L'onglet choisi a l'air enfoncé : dans ce style, c'est l'état relâché du bouton
   function showTab(sTab)
   {
      if(this._sTab != undefined)
      {
         this["_btnTab" + this._sTab].selected = true;
         this["_btnTab" + this._sTab].enabled = true;
      }
      this["_btnTab" + sTab].selected = false;
      this["_btnTab" + sTab].enabled = false;
      this._sTab = _sLastTab = sTab;
      this.gapi.hideTooltip();
      this._mcTab.removeMovieClip();
      this.attachMovie("Season" + sTab,"_mcTab",this.getNextHighestDepth(),{_x:CONTENT_X,_y:CONTENT_Y});
   }
   function click(oEvent)
   {
      if(oEvent.target == this._btnClose)
      {
         this.unloadThis();
      }
      else
      {
         this.showTab(oEvent.target._name.substr(7));
      }
   }
}
