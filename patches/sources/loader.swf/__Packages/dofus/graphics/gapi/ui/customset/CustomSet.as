class dofus.graphics.gapi.ui.customset.CustomSet extends dofus.graphics.gapi.core.DofusAdvancedComponent
{
   // « Équipement rapide » repris de Dofus Retro 1.50.2 (EMU129-60) : visuels et comportement du Retro, code réécrit.
   // Panneau de l'inventaire, à la place de la grille des objets. xG demande les ensembles au serveur, qui répond un
   // xC par emplacement ; xS y enregistre l'équipement porté, xL équipe l'ensemble (réponse xL).
   var _btnEdit;
   var _btnPreview;
   var _btnSave;
   var _cgCustomSets;
   var _ctr16;
   var _ctr8;
   var _eaSets;
   var _lblCustomSet;
   var _mcCharacter;
   var _mcMountCross;
   var _mcPetCross;
   var _mcPreview;
   var _nSelectedId;
   var _parent;
   var addToQueue;
   var api;
   var gapi;
   static var CLASS_NAME = "CustomSet";
   static var SETS_COUNT = 24;
   static var LAST_CONTAINER = 16;
   static var ICONS_PATH = "emblems/customset/";
   // Nom des champs du panneau (_lbl<nom>, _lbl<nom>Value) : textes de la lang, valeur et bonus du joueur
   static var STATS = [{name:"LP",text:"LP"},{name:"AP",text:"AP"},{name:"MP",text:"MP"},{name:"Initiative",text:"INITIATIVE"},{name:"Discernment",text:"DISCERNMENT"},{name:"Vitality",text:"VITALITY",bonus:"VitalityXtra"},{name:"Wisdom",text:"WISDOM",bonus:"WisdomXtra"},{name:"Force",text:"FORCE",bonus:"ForceXtra"},{name:"Intelligence",text:"INTELLIGENCE",bonus:"IntelligenceXtra"},{name:"Chance",text:"CHANCE",bonus:"ChanceXtra"},{name:"Agility",text:"AGILITY",bonus:"AgilityXtra"}];
   static var PLAYER_EVENTS = ["lpChanged","lpmaxChanged","apChanged","mpChanged","initiativeChanged","discernmentChanged","vitalityXtraChanged","wisdomXtraChanged","forceXtraChanged","intelligenceXtraChanged","chanceXtraChanged","agilityXtraChanged"];
   function CustomSet()
   {
      super();
   }
   static function iconFile(nIcon)
   {
      return dofus.Constants.CLIPS_PATH + dofus.graphics.gapi.ui.customset.CustomSet.ICONS_PATH + nIcon + ".swf";
   }
   function init()
   {
      super.init(false,dofus.graphics.gapi.ui.customset.CustomSet.CLASS_NAME);
   }
   function destroy()
   {
      var _loc2_ = 0;
      while(_loc2_ < PLAYER_EVENTS.length)
      {
         this.api.datacenter.Player.removeEventListener(PLAYER_EVENTS[_loc2_],this);
         _loc2_ = _loc2_ + 1;
      }
      this.gapi.hideTooltip();
   }
   function createChildren()
   {
      this._eaSets = new ank.utils.ExtendedArray();
      var _loc2_ = 0;
      while(_loc2_ < SETS_COUNT)
      {
         this._eaSets.push(this.emptySet(_loc2_));
         _loc2_ = _loc2_ + 1;
      }
      this.addToQueue({object:this,method:this.initTexts});
      this.addToQueue({object:this,method:this.addListeners});
      this.addToQueue({object:this,method:this.initData});
      this.showPreview(false);
   }
   function emptySet(nId)
   {
      return {id:nId,iconID:0,iconFile:dofus.graphics.gapi.ui.customset.CustomSet.iconFile(0),name:"",items:[],isEmpty:true};
   }
   function initTexts()
   {
      this._lblCustomSet.text = this.api.lang.getText("CUSTOM_SET_CHOOSE_SET");
      var _loc2_ = 0;
      while(_loc2_ < STATS.length)
      {
         this["_lbl" + STATS[_loc2_].name].text = this.api.lang.getText(STATS[_loc2_].text);
         _loc2_ = _loc2_ + 1;
      }
   }
   function addListeners()
   {
      var _loc2_ = [this._btnSave,this._btnPreview,this._btnEdit];
      var _loc3_ = 0;
      while(_loc3_ < _loc2_.length)
      {
         _loc2_[_loc3_].addEventListener("click",this);
         _loc2_[_loc3_].addEventListener("over",this);
         _loc2_[_loc3_].addEventListener("out",this);
         _loc3_ = _loc3_ + 1;
      }
      this._cgCustomSets.addEventListener("selectItem",this);
      this._cgCustomSets.addEventListener("dblClickItem",this);
      this._cgCustomSets.addEventListener("overItem",this);
      this._cgCustomSets.addEventListener("outItem",this);
      _loc3_ = 0;
      while(_loc3_ <= LAST_CONTAINER)
      {
         this["_ctr" + _loc3_].addEventListener("click",this);
         this["_ctr" + _loc3_].addEventListener("over",this);
         this["_ctr" + _loc3_].addEventListener("out",this);
         _loc3_ = _loc3_ + 1;
      }
      // Le LocalPlayer prévient de chaque caractéristique à part, d'où le même rafraîchissement pour toutes.
      _loc3_ = 0;
      while(_loc3_ < PLAYER_EVENTS.length)
      {
         this[PLAYER_EVENTS[_loc3_]] = this.refreshStats;
         this.api.datacenter.Player.addEventListener(PLAYER_EVENTS[_loc3_],this);
         _loc3_ = _loc3_ + 1;
      }
   }
   function initData()
   {
      this._cgCustomSets.dataProvider = this._eaSets;
      this.enableButtons();
      this.refreshStats();
      this.api.network.send("xG",false);
   }
   function refreshStats()
   {
      var _loc2_ = this.api.datacenter.Player;
      var _loc3_ = 0;
      var _loc4_;
      var _loc5_;
      while(_loc3_ < STATS.length)
      {
         _loc4_ = STATS[_loc3_];
         _loc5_ = String(_loc2_[_loc4_.name]);
         if(_loc4_.name == "LP")
         {
            _loc5_ += "/" + _loc2_.LPmax;
         }
         else if(_loc4_.name == "AP" || _loc4_.name == "MP")
         {
            _loc5_ = String(Math.max(0,_loc2_[_loc4_.name]));
         }
         else if(_loc4_.bonus != undefined && _loc2_[_loc4_.bonus] != 0)
         {
            _loc5_ += " (" + (_loc2_[_loc4_.bonus] <= 0 ? "" : "+") + _loc2_[_loc4_.bonus] + ")";
         }
         this["_lbl" + _loc4_.name + "Value"].text = _loc5_;
         _loc3_ = _loc3_ + 1;
      }
   }
   function onSetContent(sData)
   {
      // <ensemble>|<icône>|<nom>|<objets>, ou <ensemble>|0 pour un emplacement vide
      var _loc3_ = sData.split("|");
      var _loc4_ = this.emptySet(Number(_loc3_[0]));
      var _loc5_;
      var _loc6_;
      if(_loc3_.length > 2)
      {
         _loc4_.iconID = Number(_loc3_[1]);
         _loc4_.iconFile = dofus.graphics.gapi.ui.customset.CustomSet.iconFile(_loc4_.iconID);
         _loc4_.name = _loc3_[2];
         _loc4_.isEmpty = false;
         _loc5_ = _loc3_[3].split(";");
         _loc6_ = 0;
         while(_loc6_ < _loc5_.length)
         {
            if(_loc5_[_loc6_].length > 0)
            {
               _loc4_.items.push(this.api.kernel.CharactersManager.getItemObjectFromData(_loc5_[_loc6_]));
            }
            _loc6_ = _loc6_ + 1;
         }
      }
      this._eaSets.updateItem(_loc4_.id,_loc4_);
      if(_loc4_.id == this._nSelectedId)
      {
         this.showSelectedSet();
      }
   }
   function onSetEquipped(sData)
   {
      // <ensemble>|<modèles des objets introuvables ou impossibles à porter>
      var _loc3_ = sData.split("|");
      this.api.kernel.showMessage(undefined,this.api.lang.getText("CUSTOM_SET_LOADED",[this._eaSets[Number(_loc3_[0])].name]),"INFO_CHAT");
      if(_loc3_[1].length == 0)
      {
         return undefined;
      }
      var _loc4_ = _loc3_[1].split(",");
      var _loc5_ = 0;
      while(_loc5_ < _loc4_.length)
      {
         _loc4_[_loc5_] = this.api.lang.getItemUnicText(Number(_loc4_[_loc5_])).n;
         _loc5_ = _loc5_ + 1;
      }
      this.api.kernel.showMessage(undefined,this.api.lang.getText("CUSTOM_SET_MISSING_ITEMS",[_loc4_.join(", ")]),"ERROR_CHAT");
   }
   function get selectedSet()
   {
      return this._nSelectedId == undefined ? undefined : this._eaSets[this._nSelectedId];
   }
   function select(oSet)
   {
      this._nSelectedId = oSet.id;
      this.showSelectedSet();
   }
   function showSelectedSet()
   {
      var _loc2_ = this.selectedSet;
      this._lblCustomSet.text = _loc2_.isEmpty ? this.api.lang.getText("CUSTOM_SET_EMPTY_SLOT") : _loc2_.name;
      if(_loc2_.isEmpty)
      {
         this._btnPreview.selected = false;
      }
      this.enableButtons();
      this.showPreview(this._btnPreview.selected);
   }
   function enableButtons()
   {
      var _loc2_ = this.selectedSet;
      this._btnSave.enabled = _loc2_ != undefined && !_loc2_.isEmpty;
      this._btnPreview.enabled = _loc2_ != undefined && !_loc2_.isEmpty;
      this._btnEdit.enabled = _loc2_ != undefined;
   }
   function showPreview(bShow)
   {
      bShow = bShow == true;
      this._mcPreview._visible = bShow;
      this._mcCharacter._visible = bShow;
      // Croix de la monture et du familier : la monture ne fait pas partie des ensembles.
      this._mcMountCross._visible = bShow;
      this._mcPetCross._visible = false;
      var _loc3_ = 0;
      while(_loc3_ < STATS.length)
      {
         this["_lbl" + STATS[_loc3_].name]._visible = !bShow;
         this["_lbl" + STATS[_loc3_].name + "Value"]._visible = !bShow;
         _loc3_ = _loc3_ + 1;
      }
      _loc3_ = 0;
      while(_loc3_ <= LAST_CONTAINER)
      {
         this["_ctr" + _loc3_]._visible = bShow;
         this["_ctr" + _loc3_].contentData = undefined;
         _loc3_ = _loc3_ + 1;
      }
      if(!bShow)
      {
         return undefined;
      }
      var _loc4_ = this.selectedSet.items;
      _loc3_ = 0;
      while(_loc3_ < _loc4_.length)
      {
         this["_ctr" + _loc4_[_loc3_].position].contentData = _loc4_[_loc3_];
         _loc3_ = _loc3_ + 1;
      }
   }
   function equip(oSet)
   {
      if(!oSet.isEmpty && this._parent.canMoveItem())
      {
         this.api.network.send("xL" + oSet.id);
      }
   }
   function selectItem(oEvent)
   {
      this.select(oEvent.target.contentData);
   }
   function dblClickItem(oEvent)
   {
      this._cgCustomSets.selectedIndex = oEvent.target.contentData.id;
      this.select(oEvent.target.contentData);
      this.equip(oEvent.target.contentData);
   }
   function overItem(oEvent)
   {
      var _loc3_ = oEvent.target.contentData;
      this.gapi.showTooltip(_loc3_.isEmpty ? this.api.lang.getText("CUSTOM_SET_SELECT_SLOT") : _loc3_.name + "\n" + this.api.lang.getText("CUSTOM_SET_EQUIP"),oEvent.target,-20);
   }
   function outItem(oEvent)
   {
      this.gapi.hideTooltip();
   }
   function click(oEvent)
   {
      var _loc3_ = this.selectedSet;
      var _loc4_;
      switch(oEvent.target)
      {
         case this._btnSave:
            _loc4_ = this.gapi.loadUIComponent("AskYesNo","AskYesNoSaveCustomSet",{title:this.api.lang.getText("QUESTION"),text:this.api.lang.getText("CONFIRM_CUSTOM_SET",[_loc3_.name])});
            _loc4_.addEventListener("yes",this);
            break;
         case this._btnPreview:
            this.showPreview(this._btnPreview.selected);
            break;
         case this._btnEdit:
            this.gapi.loadUIComponent("CustomSetEdit","CustomSetEdit",{customSet:_loc3_});
            break;
         default:
            if(oEvent.target.contentData != undefined)
            {
               this._parent.showItemInfos(oEvent.target.contentData);
            }
      }
   }
   function yes(oEvent)
   {
      var _loc3_ = this.selectedSet;
      this.api.network.send("xS" + _loc3_.id);
      this.api.kernel.showMessage(undefined,this.api.lang.getText("CUSTOM_SET_SAVED",[_loc3_.name]),"INFO_CHAT");
   }
   function over(oEvent)
   {
      var _loc3_ = oEvent.target;
      switch(_loc3_)
      {
         case this._btnSave:
            this.gapi.showTooltip(this.api.lang.getText("CUSTOM_SET_SAVE_BTN"),_loc3_,-20);
            return;
         case this._btnPreview:
            this.gapi.showTooltip(this.api.lang.getText("CHARACTER_PREVIEW",[this._lblCustomSet.text]),_loc3_,-20);
            return;
         case this._btnEdit:
            this.gapi.showTooltip(this.api.lang.getText("CUSTOM_SET_EDIT_BTN"),_loc3_,-20);
            return;
         default:
            if(_loc3_.contentData != undefined)
            {
               this.gapi.showTooltip(_loc3_.contentData.name,_loc3_,-20,undefined,_loc3_.contentData.style + "ToolTip");
            }
      }
   }
   function out(oEvent)
   {
      this.gapi.hideTooltip();
   }
}
