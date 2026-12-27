class dofus.graphics.gapi.ui.Debug extends dofus.graphics.gapi.core.DofusAdvancedComponent
{
   var _btnClear;
   var _btnClose;
   var _btnCopy;
   var _btnMinimize;
   var _cLogs;
   var _fps;
   var _lblPrompt;
   var _mcFpsPlacer;
   var _sCommand;
   var _srCommandLineBack;
   var _srLogsBack;
   var _tiCommandLine;
   var addToQueue;
   var api;
   var attachMovie;
   var gapi;
   var getNextHighestDepth;
   var initialized;
   var unloadThis;
   static var CLASS_NAME = "Debug";
   static var MIDDLE_SIZE = 200;
   static var BIG_SIZE = 370;
   function Debug()
   {
      super();
   }
   function setPrompt(sPrompt)
   {
      if(this._lblPrompt.text == undefined)
      {
         return undefined;
      }
      this._lblPrompt.text = sPrompt + " > ";
      this._tiCommandLine._x = this._lblPrompt._x + this._lblPrompt.textWidth + 2;
      this._lblPrompt.setPreferedSize("left");
   }
   function setLogsText(sLogs)
   {
      if(this._cLogs.text == undefined)
      {
         return undefined;
      }
      this._cLogs.text = sLogs;
   }
   function set command(sCommand)
   {
      this._sCommand = sCommand;
      if(this.initialized)
      {
         this.initCommand();
      }
   }
   function refresh()
   {
      this.initData();
   }
   function clear()
   {
      this.api.datacenter.Basics.aks_a_logs = "";
      this.setLogsText("");
   }
   function showFps()
   {
      if(this._fps == undefined)
      {
         this.attachMovie("Fps","_fps",this.getNextHighestDepth(),{_x:this._mcFpsPlacer._x,_y:this._mcFpsPlacer._y,_width:this._mcFpsPlacer._width,_height:this._mcFpsPlacer._height,styleName:"DofusFps"});
      }
      else
      {
         this._fps.removeMovieClip();
      }
   }
   function init()
   {
      super.init(false,CLASS_NAME);
      this.gapi.getUIComponent("Banner").chatAutoFocus = false;
   }
   function destroy()
   {
      // Ce qui était tapé revient à la réouverture
      this.api.datacenter.Basics.debugCommandLine = this._tiCommandLine.text;
      this.gapi.getUIComponent("Banner").chatAutoFocus = true;
   }
   function callClose()
   {
      this.unloadThis();
      return true;
   }
   function createChildren()
   {
      this.addToQueue({object:this,method:this.addListeners});
      this.addToQueue({object:this,method:this.initData});
      this.addToQueue({object:this,method:this.applySizeIndex});
      this.addToQueue({object:this,method:this.initCommand});
   }
   function addListeners()
   {
      this._btnClose.addEventListener("click",this);
      this._btnClear.addEventListener("click",this);
      this._btnCopy.addEventListener("click",this);
      this._btnMinimize.addEventListener("click",this);
      this._cLogs.addEventListener("href",this);
      this.api.kernel.KeyManager.addShortcutsListener("onShortcut",this);
   }
   function initFocus()
   {
      this._tiCommandLine.setFocus();
      this._cLogs.selectable = true;
   }
   function initData()
   {
      if(this._cLogs.text == undefined)
      {
         return undefined;
      }
      this._cLogs.text = this.api.datacenter.Basics.aks_a_logs;
      this.setPrompt(this.api.datacenter.Basics.aks_a_prompt);
   }
   function initCommand()
   {
      this._tiCommandLine.text = this._sCommand != undefined ? this._sCommand : (this.api.datacenter.Basics.debugCommandLine != undefined ? this.api.datacenter.Basics.debugCommandLine : "");
      this.initFocus();
      this.addToQueue({objet:this,method:this.placeCursorAtTheEnd});
   }
   function placeCursorAtTheEnd()
   {
      this._tiCommandLine.setFocus();
      Selection.setSelection(this._tiCommandLine.text.length,1000);
   }
   function applySizeIndex()
   {
      switch(this.api.kernel.OptionsManager.getOption("DebugSizeIndex"))
      {
         case 0:
            this.maximize(MIDDLE_SIZE);
            break;
         case 1:
            this.minimize();
            break;
         case 2:
            this.maximize(BIG_SIZE);
      }
      this.initFocus();
   }
   function minimize()
   {
      this._cLogs._visible = false;
      this._srLogsBack.setSize(undefined,20);
      this._srCommandLineBack._y = this._tiCommandLine._y = this._lblPrompt._y = this._cLogs._y;
   }
   function maximize(nHeight)
   {
      this._cLogs._visible = true;
      this._cLogs.setSize(undefined,nHeight);
      this._srLogsBack.setSize(undefined,nHeight + 20);
      this._srCommandLineBack._y = this._tiCommandLine._y = this._lblPrompt._y = this._cLogs._y + nHeight;
   }
   function onShortcut(sShortcut)
   {
      var _loc3_ = true;
      var _loc4_;
      var _loc5_;
      switch(sShortcut)
      {
         case "AUTOCOMPLETE":
            if(this._tiCommandLine.focused)
            {
               this.completeCommand();
               _loc3_ = false;
            }
            break;
         case "HISTORY_UP":
            if(!this._tiCommandLine.focused)
            {
               break;
            }
            this._tiCommandLine.text = this.api.kernel.DebugConsole.getHistoryUp().value;
            this.addToQueue({object:this,method:this.placeCursorAtTheEnd});
            _loc3_ = false;
            break;
         case "HISTORY_DOWN":
            if(!this._tiCommandLine.focused)
            {
               break;
            }
            this._tiCommandLine.text = this.api.kernel.DebugConsole.getHistoryDown().value;
            this.addToQueue({object:this,method:this.placeCursorAtTheEnd});
            _loc3_ = false;
            break;
         case "TEAM_MESSAGE":
            _loc4_ = this.api.kernel.OptionsManager.getOption("DebugSizeIndex") + 1;
            _loc4_ %= 3;
            this.api.kernel.OptionsManager.setOption("DebugSizeIndex",_loc4_);
            this.applySizeIndex();
            break;
         case "ACCEPT_CURRENT_DIALOG":
            if(this._tiCommandLine.focused)
            {
               _loc5_ = this.trimCommand(this._tiCommandLine.text);
               if(_loc5_.length == 0)
               {
                  return true;
               }
               if(this._tiCommandLine.text != undefined)
               {
                  this._tiCommandLine.text = "";
               }
               this.api.kernel.DebugConsole.process(_loc5_);
            }
            else
            {
               this._tiCommandLine.setFocus();
            }
            _loc3_ = false;
      }
      return _loc3_;
   }
   function get isCommandLineFocused()
   {
      return this._tiCommandLine.focused;
   }
   function trimCommand(sCommand)
   {
      // ExtendedString.trim retire aussi les espaces du milieu
      while(sCommand.charAt(0) == " ")
      {
         sCommand = sCommand.substr(1);
      }
      while(sCommand.length > 0 && sCommand.charAt(sCommand.length - 1) == " ")
      {
         sCommand = sCommand.substr(0,sCommand.length - 1);
      }
      return sCommand;
   }
   function completeCommand()
   {
      if(this._tiCommandLine.text.charAt(0) != "/")
      {
         return undefined;
      }
      var _loc2_ = this.api.kernel.DebugConsole.autoCompletion(this.api.kernel.DebugConsole.getCommandNames(),this._tiCommandLine.text.substr(1));
      if(!_loc2_.isFull)
      {
         if(_loc2_.list == undefined || _loc2_.list.length == 0)
         {
            this.api.sounds.events.onError();
         }
         else
         {
            this.api.ui.showTooltip(_loc2_.list.sort().join(", "),0,520);
         }
      }
      this._tiCommandLine.text = "/" + _loc2_.result + (!_loc2_.isFull ? "" : " ");
      this.addToQueue({object:this,method:this.placeCursorAtTheEnd});
   }
   function click(oEvent)
   {
      var _loc3_;
      switch(oEvent.target)
      {
         case this._btnClose:
            this.callClose();
            break;
         case this._btnClear:
            this.clear();
            break;
         case this._btnCopy:
            System.setClipboard(this._cLogs.text);
            break;
         case this._btnMinimize:
            _loc3_ = this.api.kernel.OptionsManager.getOption("DebugSizeIndex") + 1;
            _loc3_ %= 3;
            this.api.kernel.OptionsManager.setOption("DebugSizeIndex",_loc3_);
            this.applySizeIndex();
         default:
            return;
      }
   }
   function href(oEvent)
   {
      var _loc3_ = oEvent.params.split(",");
      switch(_loc3_[0])
      {
         case "ShowPlayerPopupMenu":
            this.api.kernel.GameManager.showPlayerPopupMenu(undefined,_loc3_[1]);
            break;
         case "ExecCmd":
            this._tiCommandLine.text = _loc3_[1].split("%2C").join(",");
            if(_loc3_[2] == "true" || _loc3_[2] == true)
            {
               this._tiCommandLine.setFocus();
               this.onShortcut("ACCEPT_CURRENT_DIALOG");
            }
         default:
            return;
      }
   }
}
