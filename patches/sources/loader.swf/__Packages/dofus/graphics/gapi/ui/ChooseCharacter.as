class dofus.graphics.gapi.ui.ChooseCharacter extends dofus.graphics.gapi.core.DofusAdvancedComponent
{
   var _aSpriteList;
   var _bShowComboBox;
   var _btnArrowLeft;
   var _btnArrowRight;
   var _btnBack;
   var _btnCreate;
   var _btnPlay;
   var _btnSubscribe;
   var _cciSprite0;
   var _cciSprite1;
   var _cciSprite2;
   var _cciSprite3;
   var _cciSprite4;
   var _lblAccount;
   var _lblCopyright;
   var _lblLogin;
   var _lblRemainingTime;
   var _lblServer;
   var _lblTitle;
   var _nCharacterCount;
   var _nCharacterStartIndex;
   var _nRemainingTime;
   var _nSaveLastClick;
   var _nSelectedIndex;
   var _mcArrowNext;
   var _mcLoginBg;
   var _target;
   var _parent;
   var addToQueue;
   var api;
   var gapi;
   var getURL;
   var gotoAndStop;
   var initialized;
   static var CLASS_NAME = "ChooseCharacter";
   function ChooseCharacter()
   {
      super();
   }
   function set spriteList(aSpriteList)
   {
      this._aSpriteList = aSpriteList;
      if(this.initialized)
      {
         this.initData();
      }
   }
   function set remainingTime(nRemainingTime)
   {
      this._nRemainingTime = nRemainingTime;
   }
   function set showComboBox(bShowComboBox)
   {
      this._bShowComboBox = bShowComboBox;
   }
   function set characterCount(nCharacterCount)
   {
      this._nCharacterCount = nCharacterCount;
   }
   function init()
   {
      super.init(false,CLASS_NAME);
      dofus.graphics.gapi.ui.banner.WaitingChat.open(this.api);
      // Pas d'abonnement sur nos serveurs.
      this._btnSubscribe._visible = false;
      this._lblRemainingTime._visible = false;
   }
   function createChildren()
   {
      this.addToQueue({object:this,method:this.addListeners});
      this.addToQueue({object:this,method:this.initData});
      this.addToQueue({object:this,method:this.initTexts});
      this._btnPlay._visible = false;
   }
   function addListeners()
   {
      var ref = this;
      this._cciSprite0.addEventListener("select",this);
      this._cciSprite1.addEventListener("select",this);
      this._cciSprite2.addEventListener("select",this);
      this._cciSprite3.addEventListener("select",this);
      this._cciSprite4.addEventListener("select",this);
      this._cciSprite0.addEventListener("remove",this);
      this._cciSprite1.addEventListener("remove",this);
      this._cciSprite2.addEventListener("remove",this);
      this._cciSprite3.addEventListener("remove",this);
      this._cciSprite4.addEventListener("remove",this);
      this._cciSprite0.addEventListener("reset",this);
      this._cciSprite1.addEventListener("reset",this);
      this._cciSprite2.addEventListener("reset",this);
      this._cciSprite3.addEventListener("reset",this);
      this._cciSprite4.addEventListener("reset",this);
      this._btnPlay.addEventListener("click",this);
      this._btnCreate.addEventListener("click",this);
      this._btnSubscribe.addEventListener("click",this);
      this._btnBack.addEventListener("click",this);
      this._btnArrowLeft.onRelease = function()
      {
         ref.scrollCharacters(-1);
      };
      // La flèche de droite du 1.29 a une image vide une fois allumée : on prend celle de gauche, retournée.
      this._mcArrowNext = this._btnArrowLeft.duplicateMovieClip("_mcArrowNext",this.getNextHighestDepth());
      this._mcArrowNext._xscale = - this._btnArrowLeft._xscale;
      this._mcArrowNext._x = 684.7;
      this._btnArrowRight._visible = false;
      this._mcArrowNext.onRelease = function()
      {
         ref.scrollCharacters(1);
      };
      this.api.kernel.StreamingDisplayManager.onCharacterChoice();
      ank.utils.MouseEvents.addListener(this);
      // Les raccourcis du joueur ne sont sinon chargés qu'à l'entrée en jeu.
      this.api.kernel.KeyManager.onSetChange(this.api.kernel.OptionsManager.getOption("ShortcutSet"));
      this.api.kernel.KeyManager.addShortcutsListener("onShortcut",this);
   }
   function updateCharactersList()
   {
      var _loc2_ = 0;
      var _loc3_;
      while(_loc2_ < 5)
      {
         _loc3_ = this["_cciSprite" + _loc2_];
         _loc3_.showComboBox = this._bShowComboBox;
         _loc3_.params = {index:_loc2_ + this._nCharacterStartIndex};
         _loc3_.data = this._aSpriteList[_loc2_ + this._nCharacterStartIndex];
         _loc3_.enabled = this._aSpriteList[_loc2_ + this._nCharacterStartIndex] != undefined;
         _loc3_.isDead = _loc3_.data.isDead;
         _loc3_.death = _loc3_.data.deathCount;
         _loc3_.deathState = _loc3_.data.deathState;
         _loc3_.selected = this._nSelectedIndex != undefined && this._nSelectedIndex == _loc2_ + this._nCharacterStartIndex;
         _loc2_ = _loc2_ + 1;
      }
      this._btnArrowLeft.gotoAndStop(this._nCharacterStartIndex > 0 ? "on" : "off");
      this._mcArrowNext.gotoAndStop(this._nCharacterStartIndex < this._aSpriteList.length - 5 ? "on" : "off");
   }
   function scrollCharacters(nOffset)
   {
      var nIndex = this._nCharacterStartIndex + nOffset;
      if(nIndex < 0 || nIndex > this._aSpriteList.length - 5)
      {
         return undefined;
      }
      this._nCharacterStartIndex = nIndex;
      this.updateCharactersList();
   }
   function initData()
   {
      this.api.datacenter.Basics.inGame = false;
      var bScroll = this._aSpriteList.length > 5;
      this._btnArrowLeft._visible = bScroll;
      this._mcArrowNext._visible = bScroll;
      this._nCharacterStartIndex = 0;
      this._lblRemainingTime.text = this.api.kernel.GameManager.getRemainingString(this._nRemainingTime);
      this._lblRemainingTime.styleName = this._nRemainingTime != 0 ? "WhiteRightSmallBoldLabel" : "RedRightSmallBoldLabel";
      this._btnSubscribe.enabled = this._nRemainingTime != -1;
      if(this._aSpriteList.length == 0)
      {
         this._btnPlay._visible = false;
      }
      else
      {
         this._btnPlay._visible = true;
      }
      if(!this.api.config.isStreaming)
      {
         this._lblLogin.onRollOver = function()
         {
            this._parent.gapi.showTooltip(this._parent.api.lang.getText("PSEUDO_DOFUS_INFOS"),this,20,undefined);
         };
         this._lblLogin.onRollOut = function()
         {
            this._parent.gapi.hideTooltip();
         };
         this._lblLogin.onRelease = function()
         {
            var _loc2_ = this._parent.api.lang.getText("PSEUDO_DOFUS_LINK");
            if(_loc2_ != undefined && _loc2_ != "")
            {
               this.getURL(_loc2_,"_blank");
            }
         };
      }
      this.updateCharactersList();
      this._btnBack._visible = !this.api.config.isStreaming;
   }
   function initTexts()
   {
      // Bandeau et texte du pseudo aussi larges que dans Dofus Retro.
      this._mcLoginBg._x = 361.9;
      this._mcLoginBg._width = 311.3;
      this._lblLogin._x = 385.9;
      this._lblLogin.setSize(263,20);
      this._lblCopyright._y = 532;
      this._lblTitle.text = this.api.lang.getText("CHOOSE_TITLE");
      this._btnPlay.label = this.api.lang.getText("MENU_PLAY");
      this._btnCreate.label = this.api.lang.getText("CREATE_CHARACTER");
      this._btnSubscribe.label = this.api.lang.getText("SUBSCRIPTION");
      this._btnBack.label = this.api.lang.getText("CHANGE_SERVER");
      var dNow = new Date();
      this._lblCopyright.text = this.api.lang.getText("COPYRIGHT",[dNow.getUTCFullYear()]);
      this._lblAccount.text = this.api.lang.getText("ACCOUNT_INFO");
      if(!this.api.config.isStreaming)
      {
         this._lblLogin.text = this.api.datacenter.Basics.dofusPseudo;
      }
      else
      {
         this._lblLogin.text = this.api.lang.getText("POPUP_GAME_BEGINNING_TITLE");
      }
      this._lblServer.text = this.api.lang.getText("CURRENT_SERVER",[this.api.datacenter.Basics.aks_current_server.label]);
   }
   function select(oEvent)
   {
      var _loc3_ = oEvent.target.params.index;
      this["_cciSprite" + (this._nSelectedIndex - this._nCharacterStartIndex)].selected = false;
      if(this._nSelectedIndex == _loc3_)
      {
         delete this._nSelectedIndex;
      }
      else
      {
         this._nSelectedIndex = _loc3_;
      }
      if(getTimer() - this._nSaveLastClick < ank.gapi.Gapi.DBLCLICK_DELAY)
      {
         this._nSelectedIndex = _loc3_;
         this.click({target:this._btnPlay});
         return undefined;
      }
      this._nSaveLastClick = getTimer();
   }
   function remove(oEvent)
   {
      var _loc3_ = oEvent.target.params.index;
      if(this.api.lang.getConfigText("SECRET_ANSWER_ON_DELETE") && (this._aSpriteList[_loc3_].Level >= this.api.lang.getConfigText("SECRET_ANSWER_SINCE_LEVEL") && (this.api.datacenter.Basics.aks_secret_question != undefined && this.api.datacenter.Basics.aks_secret_question.length > 0)))
      {
         this.gapi.loadUIComponent("AskSecretAnswer","AskSecretAnswer",{title:this.api.lang.getText("DELETE_WORD"),charToDelete:this._aSpriteList[_loc3_]});
      }
      else
      {
         this.api.kernel.showMessage(this.api.lang.getText("DELETE_WORD"),this.api.lang.getText("DO_U_DELETE_A",[this._aSpriteList[_loc3_].name]),"CAUTION_YESNO",{name:"Delete",listener:this,params:{index:_loc3_}});
      }
   }
   function reset(oEvent)
   {
      var _loc3_ = this._aSpriteList[oEvent.target.params.index].id;
      var _loc4_ = this.gapi.loadUIComponent("AskYesNo","AskYesReset",{title:this.api.lang.getText("RESET_SHORTCUT"),text:this.api.lang.getText("DO_U_RESET_CHARACTER"),params:{index:_loc3_}});
      _loc4_.addEventListener("yes",this);
   }
   function click(oEvent)
   {
      switch(oEvent.target._name)
      {
         case "_btnPlay":
            if(this._nSelectedIndex == undefined)
            {
               this.api.kernel.showMessage(undefined,this.api.lang.getText("SELECT_CHARACTER"),"ERROR_BOX",{name:"NoSelect"});
            }
            else
            {
               this.api.network.Account.setCharacter(this._aSpriteList[this._nSelectedIndex].id);
            }
            break;
         case "_btnCreate":
            // Le serveur refuse lui-même un compte plein, selon son propre maximum.
            this.gapi.loadUIComponent("CreateCharacter","CreateCharacter",{remainingTime:this._nRemainingTime});
            this.gapi.unloadUIComponent("ChooseCharacter");
            break;
         case "_btnSubscribe":
            _root.getURL(this.api.lang.getConfigText("PAY_LINK"),"_blank");
            break;
         case "_btnBack":
            this.api.kernel.changeServer(true);
         case "_btnChangeServer":
         default:
            return;
      }
   }
   function yes(oEvent)
   {
      switch(oEvent.target._name)
      {
         case "AskYesReset":
            this.api.network.Account.resetCharacter(oEvent.params.index);
            break;
         case "AskYesNoDelete":
            this.api.network.Account.deleteCharacter(this._aSpriteList[oEvent.params.index].id);
         default:
            return;
      }
   }
   // Comme dans Dofus Retro : molette et raccourcis « précédent » et « suivant ».
   function onMouseWheel(nDelta, mc)
   {
      if(Key.isDown(Key.CONTROL) && !Key.isDown(Key.SHIFT))
      {
         return undefined;
      }
      if(mc == undefined || String(mc._target).indexOf(this._target) != -1)
      {
         this.scrollCharacters(nDelta <= 0 ? 1 : -1);
      }
   }
   function onShortcut(sShortcut)
   {
      if(Selection.getFocus() != null)
      {
         return undefined;
      }
      if(sShortcut == "CODE_PREVIOUS")
      {
         this.scrollCharacters(-1);
      }
      else if(sShortcut == "CODE_NEXT")
      {
         this.scrollCharacters(1);
      }
   }
}
