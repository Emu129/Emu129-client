class dofus.graphics.gapi.ui.TitleAndOrnament extends dofus.graphics.gapi.core.DofusAdvancedComponent
{
   // Fenêtre Titres reprise de Dofus Retro 1.50.2 (EMU129-43) : visuels et comportement du Retro, code réécrit.
   // Le serveur envoie les titres du personnage (nT) et en fait porter un (nt<numéro>, nt0 : aucun).
   var _btnClose;
   var _btnReset;
   var _btnSave;
   var _btnShowWings;
   var _eaTitles;
   var _lblShowWings;
   var _lblTitle;
   var _lstTitle;
   var _mcPreview;
   var _nSelectedId;
   var _nWornId;
   var _previewCenter;
   var _svCharacter;
   var _tiSearch;
   var _winBackground;
   var addToQueue;
   var api;
   var createEmptyMovieClip;
   var gapi;
   var getNextHighestDepth;
   static var CLASS_NAME = "TitleAndOrnament";
   static var PREVIEW_TEXT_OFFSET = 95;
   static var WINDOW_Y_OFFSET = -27;
   function TitleAndOrnament()
   {
      super();
   }
   function init()
   {
      super.init(false,dofus.graphics.gapi.ui.TitleAndOrnament.CLASS_NAME);
      // La fenêtre du Retro descend jusqu'à y=457 : on la remonte pour qu'elle ne passe pas sous le bandeau.
      this._y = dofus.graphics.gapi.ui.TitleAndOrnament.WINDOW_Y_OFFSET;
   }
   function callClose()
   {
      this.unloadThis();
      return true;
   }
   function createChildren()
   {
      this._eaTitles = new ank.utils.ExtendedArray();
      this._nWornId = 0;
      this._nSelectedId = 0;
      this.addToQueue({object:this,method:this.initSearch});
      this.addToQueue({object:this,method:this.initTexts});
      this.addToQueue({object:this,method:this.addListeners});
      this.addToQueue({object:this,method:this.initPreview});
      this.addToQueue({object:this,method:this.requestTitles});
   }
   function initTexts()
   {
      this._winBackground.title = this.api.lang.getText("TITLES");
      this._lblTitle.text = this.api.lang.getText("YOUR_TITLES");
      this._btnSave.label = this.api.lang.getText("SAVE");
      this._btnReset.label = this.api.lang.getText("REINIT_WORD");
      this._lblShowWings.text = this.api.lang.getText("WINGS_IN_PREVIEW");
   }
   function initSearch()
   {
      // Le champ texte du TextInput 1.29 fait 40 px de haut et recouvre les premières lignes de la liste :
      // on passe la liste au premier plan pour qu'elle reçoive les clics.
      this._lstTitle.swapDepths(this.getNextHighestDepth());
   }
   function addListeners()
   {
      this._btnClose.addEventListener("click",this);
      this._btnSave.addEventListener("click",this);
      this._btnReset.addEventListener("click",this);
      this._btnShowWings.addEventListener("click",this);
      this._lstTitle.addEventListener("itemSelected",this);
      this._tiSearch.addEventListener("change",this);
   }
   function initPreview()
   {
      this._svCharacter.zoom = 200;
      this._svCharacter.spriteData = ank.battlefield.datacenter.Sprite(this.api.datacenter.Player.data);
      this._mcPreview = this.createEmptyMovieClip("_mcPreview",this.getNextHighestDepth());
      this._mcPreview._x = this._previewCenter._x;
      this._mcPreview._y = this._previewCenter._y - dofus.graphics.gapi.ui.TitleAndOrnament.PREVIEW_TEXT_OFFSET;
      this.drawPreview();
   }
   function requestTitles()
   {
      this.api.network.send("nT");
   }
   function setTitleList(sData)
   {
      // <porté>|<numéro>:<titre>*<paramètre>,...
      var _loc3_ = sData.split("|");
      this._nWornId = Number(_loc3_[0]);
      if(_global.isNaN(this._nWornId))
      {
         this._nWornId = 0;
      }
      this._eaTitles = new ank.utils.ExtendedArray();
      var _loc4_ = _loc3_[1] == undefined || _loc3_[1] == "" ? new Array() : _loc3_[1].split(",");
      var _loc5_ = 0;
      var _loc6_;
      var _loc7_;
      var _loc8_;
      while(_loc5_ < _loc4_.length)
      {
         _loc6_ = _loc4_[_loc5_].split(":");
         _loc7_ = String(_loc6_[1]).split("*");
         _loc8_ = this.createTitle(Number(_loc6_[0]),Number(_loc7_[0]),_loc7_.slice(1).join("*"));
         if(_loc8_ != undefined)
         {
            this._eaTitles.push(_loc8_);
         }
         _loc5_ = _loc5_ + 1;
      }
      this._eaTitles.sortOn("sortKey",Array.CASEINSENSITIVE);
      this._nSelectedId = this._nWornId;
      this.updateTitleList();
      this.drawPreview();
   }
   function createTitle(nId, nTitle, sParam)
   {
      var _loc5_ = this.api.lang.getTitle(nTitle);
      if(_loc5_ == undefined || _global.isNaN(nId))
      {
         return undefined;
      }
      var _loc6_ = this.api.datacenter.Player.Sex == 1 && _loc5_.tf != undefined ? _loc5_.tf : _loc5_.t;
      var _loc7_ = _loc5_.pt != 1 ? sParam : this.api.lang.getMonsters()[_global.parseInt(sParam)].n;
      _loc6_ = _loc6_.split("%1").join(_loc7_);
      return {id:nId,label:_loc6_,sortKey:_loc6_,color:_loc5_.c,type:1};
   }
   function updateTitleList()
   {
      var _loc2_ = this._tiSearch.text == undefined ? "" : this._tiSearch.text.toLowerCase();
      var _loc3_ = new ank.utils.ExtendedArray();
      _loc3_.push({id:0,label:this.api.lang.getText("TITLE_NONE")});
      var _loc4_ = 0;
      var _loc5_ = 0;
      while(_loc5_ < this._eaTitles.length)
      {
         if(_loc2_ == "" || this._eaTitles[_loc5_].label.toLowerCase().indexOf(_loc2_) != -1)
         {
            _loc3_.push(this._eaTitles[_loc5_]);
            if(this._eaTitles[_loc5_].id == this._nSelectedId)
            {
               _loc4_ = _loc3_.length - 1;
            }
         }
         _loc5_ = _loc5_ + 1;
      }
      this._lstTitle.dataProvider = _loc3_;
      this._lstTitle.selectedIndex = _loc4_;
      this.updateButtons();
   }
   function updateButtons()
   {
      this._btnSave.enabled = this._nSelectedId != this._nWornId;
      this._btnReset.enabled = this._nSelectedId != this._nWornId;
   }
   function selectedTitle()
   {
      var _loc2_ = 0;
      while(_loc2_ < this._eaTitles.length)
      {
         if(this._eaTitles[_loc2_].id == this._nSelectedId)
         {
            return this._eaTitles[_loc2_];
         }
         _loc2_ = _loc2_ + 1;
      }
      return undefined;
   }
   function drawPreview()
   {
      if(this._mcPreview == undefined)
      {
         return undefined;
      }
      this._mcPreview._ohPreview.removeMovieClip();
      var _loc2_ = this.api.datacenter.Player.data;
      var _loc3_ = this.selectedTitle();
      var _loc4_ = _loc3_ == undefined ? undefined : {text:"« " + _loc3_.label + " »",color:_loc3_.color};
      var _loc5_;
      var _loc6_;
      if(this._btnShowWings.selected)
      {
         _loc5_ = this.wingsFile(_loc2_);
         _loc6_ = this.wingsFrame(_loc2_);
      }
      if(_loc2_.guildName != undefined && _loc2_.guildName.length != 0)
      {
         this._mcPreview.attachClassMovie(dofus.graphics.battlefield.GuildOverHead,"_ohPreview",1,[_loc2_.guildName,_loc2_.name,_loc2_.emblem,_loc5_,_loc6_,_loc2_.pvpGain,_loc4_]);
      }
      else
      {
         this._mcPreview.attachClassMovie(dofus.graphics.battlefield.TextOverHead,"_ohPreview",1,[_loc2_.name,_loc5_,dofus.Constants.OVERHEAD_TEXT_CHARACTER,_loc6_,_loc2_.pvpGain,_loc4_]);
      }
   }
   function wingsFile(oData)
   {
      // Ailes d'alignement, comme au-dessus du personnage sur la carte
      return !oData.alignment.fallenAngelDemon ? dofus.Constants.DEMON_ANGEL_FILE : dofus.Constants.FALLEN_DEMON_ANGEL_FILE;
   }
   function wingsFrame(oData)
   {
      var _loc3_ = !oData.haveFakeAlignement ? oData.alignment.index : oData.fakeAlignment.index;
      if(oData.rank.value <= 0)
      {
         return undefined;
      }
      if(_loc3_ == 1)
      {
         return oData.rank.value;
      }
      if(_loc3_ == 2)
      {
         return 10 + oData.rank.value;
      }
      if(_loc3_ == 3)
      {
         return 20 + oData.rank.value;
      }
      return undefined;
   }
   function click(oEvent)
   {
      switch(oEvent.target._name)
      {
         case "_btnClose":
            this.callClose();
            break;
         case "_btnSave":
            this.api.network.send("nt" + this._nSelectedId);
            break;
         case "_btnReset":
            this._nSelectedId = this._nWornId;
            this.updateTitleList();
            this.drawPreview();
            break;
         case "_btnShowWings":
            this.drawPreview();
      }
   }
   function itemSelected(oEvent)
   {
      this._nSelectedId = oEvent.row.item.id;
      this.updateButtons();
      this.drawPreview();
   }
   function change(oEvent)
   {
      this.updateTitleList();
   }
}
