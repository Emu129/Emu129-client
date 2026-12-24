class dofus.graphics.gapi.ui.customset.CustomSetEdit extends dofus.graphics.gapi.core.DofusAdvancedComponent
{
   // « Personnalisation » d'un ensemble d'équipement, reprise de Dofus Retro 1.50.2 (EMU129-60) : nom et icône.
   // Sur un emplacement vide, valider crée l'ensemble avec l'équipement porté.
   var _btnClose;
   var _btnDelete;
   var _btnSave;
   var _cgGrid;
   var _eaIcons;
   var _lblIcon;
   var _lblName;
   var _nIcon;
   var _oSet;
   var _tiName;
   var _winBackground;
   var addToQueue;
   var api;
   var gapi;
   var unloadThis;
   static var CLASS_NAME = "CustomSetEdit";
   static var ICONS_COUNT = 40;
   static var ICONS_PER_ROW = 5;
   static var NAME_MIN_CHARS = 3;
   static var NAME_MAX_CHARS = 20;
   function CustomSetEdit()
   {
      super();
   }
   function set customSet(oSet)
   {
      this._oSet = oSet;
   }
   function init()
   {
      super.init(false,dofus.graphics.gapi.ui.customset.CustomSetEdit.CLASS_NAME);
   }
   function callClose()
   {
      this.unloadThis();
      return true;
   }
   function createChildren()
   {
      this._nIcon = this._oSet.isEmpty ? 1 : this._oSet.iconID;
      this._eaIcons = new ank.utils.ExtendedArray();
      var _loc2_ = 1;
      while(_loc2_ <= ICONS_COUNT)
      {
         this._eaIcons.push({iconID:_loc2_,iconFile:dofus.graphics.gapi.ui.customset.CustomSet.iconFile(_loc2_)});
         _loc2_ = _loc2_ + 1;
      }
      this.addToQueue({object:this,method:this.initTexts});
      this.addToQueue({object:this,method:this.addListeners});
      this.addToQueue({object:this,method:this.initData});
   }
   function initTexts()
   {
      this._winBackground.title = this.api.lang.getText("CUSTOM_SET_EDIT");
      this._lblName.text = this.api.lang.getText("CUSTOM_SET_NAME");
      this._lblIcon.text = this.api.lang.getText("CUSTOM_SET_ICON");
      this._btnDelete.label = this.api.lang.getText("DELETE_WORD");
      this._btnSave.label = this.api.lang.getText("VALIDATE");
   }
   function addListeners()
   {
      this._btnClose.addEventListener("click",this);
      this._btnDelete.addEventListener("click",this);
      this._btnSave.addEventListener("click",this);
      this._cgGrid.addEventListener("selectItem",this);
      this._cgGrid.addEventListener("dblClickItem",this);
   }
   function initData()
   {
      this._btnDelete.enabled = !this._oSet.isEmpty;
      this._tiName.restrict = "\\-a-zA-ZÀ-ÖØ-öø-ÿ0-9_.!?:;,\' ";
      this._tiName.maxChars = NAME_MAX_CHARS;
      this._tiName.text = this._oSet.name;
      this._tiName.setFocus();
      this._cgGrid.dataProvider = this._eaIcons;
      this._cgGrid.setVPosition(Math.floor((this._nIcon - 1) / ICONS_PER_ROW) - 1);
      this._cgGrid.selectedIndex = this._nIcon - 1;
   }
   function save()
   {
      var _loc2_ = this._tiName.text;
      if(_loc2_.length < NAME_MIN_CHARS || _loc2_.length > NAME_MAX_CHARS || _loc2_.split(" ").join("").length == 0)
      {
         this.api.kernel.showMessage(undefined,this.api.lang.getText("CUSTOM_SET_INVALID_NAME"),"ERROR_BOX");
         return undefined;
      }
      this.api.network.send("xE" + this._oSet.id + "|" + this._nIcon + "|" + _loc2_);
      this.api.kernel.showMessage(undefined,this.api.lang.getText(this._oSet.isEmpty ? "CUSTOM_SET_SAVED" : "CUSTOM_SET_EDITED",[_loc2_]),"INFO_CHAT");
      this.callClose();
   }
   function click(oEvent)
   {
      var _loc3_;
      switch(oEvent.target)
      {
         case this._btnClose:
            this.callClose();
            break;
         case this._btnSave:
            this.save();
            break;
         case this._btnDelete:
            _loc3_ = this.gapi.loadUIComponent("AskYesNo","AskYesNoDeleteCustomSet",{title:this.api.lang.getText("QUESTION"),text:this.api.lang.getText("CONFIRM_DELETE_CUSTOM_SET",[this._oSet.name])});
            _loc3_.addEventListener("yes",this);
      }
   }
   function yes(oEvent)
   {
      this.api.network.send("xD" + this._oSet.id);
      this.api.kernel.showMessage(undefined,this.api.lang.getText("CUSTOM_SET_DELETED",[this._oSet.name]),"INFO_CHAT");
      this.callClose();
   }
   function selectItem(oEvent)
   {
      if(oEvent.target.contentData != undefined)
      {
         this._nIcon = oEvent.target.contentData.iconID;
      }
   }
   function dblClickItem(oEvent)
   {
      this.selectItem(oEvent);
      this.save();
   }
}
