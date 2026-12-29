class dofus.utils.consoleParsers.ChatConsoleParser extends dofus.utils.consoleParsers.AbstractConsoleParser
{
   var _aWhisperHistory;
   var _nWhisperHistoryPointer;
   function ChatConsoleParser(oAPI)
   {
      super();
      this.initialize(oAPI);
   }
   function initialize(oAPI)
   {
      super.initialize(oAPI);
      this._aWhisperHistory = new Array();
      this._nWhisperHistoryPointer = 0;
   }
   function process(sCmd, oParams)
   {
      super.process(sCmd,oParams);
      sCmd = this.parseSpecialDatas(sCmd);
      var _loc5_;
      var _loc6_;
      var _loc7_;
      var _loc8_;
      var _loc9_;
      var _loc10_;
      var _loc11_;
      var _loc12_;
      var _loc13_;
      var _loc14_;
      var _loc15_;
      var _loc16_;
      var _loc17_;
      var _loc18_;
      var _loc19_;
      if(sCmd.charAt(0) == "/")
      {
         _loc5_ = sCmd.split(" ");
         _loc6_ = _loc5_[0].substr(1).toUpperCase();
         _loc5_.splice(0,1);
         while(_loc5_[0].length == 0)
         {
            _loc5_.splice(0,1);
         }
         switch(_loc6_)
         {
            case "HELP":
            case "H":
            case "?":
               this.showCommandResult(this.api.lang.getText("COMMANDS_HELP"));
               break;
            case "VERSION":
            case "VER":
            case "ABOUT":
               _loc7_ = "--------------------------------------------------------------\n";
               _loc7_ += dofus.utils.ClientVersion.getGameText(true) + "\n";
               _loc7_ += "(c) ANKAMA GAMES\n";
               _loc7_ += dofus.utils.ClientVersion.getPlayerText(true) + "\n";
               _loc7_ += "--------------------------------------------------------------";
               this.showCommandResult(_loc7_);
               break;
            case "S":
               this.api.network.Chat.send(_loc5_.join(" "),"*",oParams);
               break;
            case "ROLL":
               this.rollDices("/" + _loc6_.toLowerCase(),String(_loc5_[0]).toLowerCase());
               break;
            case "AUTOSCROLL":
               switch(_loc5_[0])
               {
                  case "enable":
                  case "on":
                     dofus.graphics.gapi.ui.Banner(this.api.ui.getUIComponent("Banner")).setChatAutoScroll(true);
                     this.showCommandResult("Défilement automatique du chat réactivé");
                     break;
                  case "disable":
                  case "off":
                     dofus.graphics.gapi.ui.Banner(this.api.ui.getUIComponent("Banner")).setChatAutoScroll(false);
                     this.showCommandResult("Défilement automatique du chat désactivé");
                     break;
                  default:
                     this.api.kernel.showMessage(undefined,this.api.lang.getText("SYNTAX_ERROR",["/autoscroll [enable|on|disable|off]"]),"ERROR_CHAT");
               }
               break;
            case "TACTIC":
               if(this.api.datacenter.Game.isFight)
               {
                  this.api.ui.getUIComponent("FightOptionButtons").toggleTacticMode();
               }
               break;
            case "T":
               this.api.network.Chat.send(_loc5_.join(" "),"#",oParams);
               break;
            case "G":
               if(this.api.datacenter.Player.guildInfos != undefined)
               {
                  this.api.network.Chat.send(_loc5_.join(" "),"%",oParams);
               }
               break;
            case "P":
               if(this.api.ui.getUIComponent("Party") != undefined)
               {
                  this.api.network.Chat.send(_loc5_.join(" "),"$",oParams);
               }
               break;
            case "A":
               this.api.network.Chat.send(_loc5_.join(" "),"!",oParams);
               break;
            case "R":
               this.api.network.Chat.send(_loc5_.join(" "),"?",oParams);
               break;
            case "B":
               this.api.network.Chat.send(_loc5_.join(" "),":",oParams);
               break;
            case "V":
               this.api.network.Chat.send(_loc5_.join(" "),"&",oParams);
               break;
            case "I":
               this.api.network.Chat.send(_loc5_.join(" "),"^",oParams);
               break;
            case "Q":
               if(this.api.datacenter.Player.isAuthorized)
               {
                  this.api.network.Chat.send(_loc5_.join(" "),"@",oParams);
               }
               break;
            case "M":
               this.api.network.Chat.send(_loc5_.join(" "),"¤",oParams);
               break;
            case "W":
            case "MSG":
            case "WHISPER":
               if(_loc5_.length < 2)
               {
                  this.api.kernel.showMessage(undefined,this.api.lang.getText("SYNTAX_ERROR",[" /w &lt;" + this.api.lang.getText("NAME") + "&gt; &lt;" + this.api.lang.getText("MSG") + "&gt;"]),"ERROR_CHAT");
                  break;
               }
               _loc8_ = _loc5_[0];
               if(_loc8_.length < 2)
               {
                  this.api.kernel.showMessage(undefined,this.api.lang.getText("SYNTAX_ERROR",[" /w &lt;" + this.api.lang.getText("NAME") + "&gt; &lt;" + this.api.lang.getText("MSG") + "&gt;"]),"ERROR_CHAT");
                  break;
               }
               _loc5_.shift();
               _loc9_ = _loc5_.join(" ");
               this.pushWhisper("/w " + _loc8_ + " ");
               this.api.network.Chat.send(_loc9_,_loc8_,oParams);
               break;
            case "WA":
               // Message de modération, en rouge : le serveur le reçoit comme la commande « !mp »
               if(!this.api.datacenter.Player.isAuthorized)
               {
                  this.api.kernel.showMessage(undefined,this.api.lang.getText("UNKNOW_COMMAND",[_loc6_]),"ERROR_CHAT");
                  break;
               }
               if(_loc5_.length < 2 || _loc5_[0].length < 2)
               {
                  this.api.kernel.showMessage(undefined,this.api.lang.getText("SYNTAX_ERROR",[" /wa &lt;" + this.api.lang.getText("NAME") + "&gt; &lt;" + this.api.lang.getText("MSG") + "&gt;"]),"ERROR_CHAT");
                  break;
               }
               this.pushWhisper("/wa " + _loc5_[0] + " ");
               this.api.network.Chat.send("!mp " + _loc5_.join(" "),"*");
               break;
            case "WHOAMI":
               this.api.network.Basics.whoAmI();
               break;
            case "WHOIS":
               if(_loc5_.length == 0)
               {
                  this.api.kernel.showMessage(undefined,this.api.lang.getText("SYNTAX_ERROR",[" /whois &lt;" + this.api.lang.getText("NAME") + "&gt;"]),"ERROR_CHAT");
                  break;
               }
               this.api.network.Basics.whoIs(_loc5_[0]);
               break;
            case "F":
            case "FRIEND":
            case "FRIENDS":
               switch(_loc5_[0].toUpperCase())
               {
                  case "A":
                  case "+":
                     this.api.network.Friends.addFriend(_loc5_[1]);
                     break;
                  case "D":
                  case "R":
                  case "-":
                     this.api.network.Friends.removeFriend(_loc5_[1]);
                     break;
                  case "L":
                     this.api.network.Friends.getFriendsList();
                     break;
                  default:
                     this.api.kernel.showMessage(undefined,this.api.lang.getText("SYNTAX_ERROR",[" /f &lt;A/D/L&gt; &lt;" + this.api.lang.getText("NAME") + "&gt;"]),"ERROR_CHAT");
               }
               break;
            case "IGNORE":
            case "ENEMY":
               switch(_loc5_[0].toUpperCase())
               {
                  case "A":
                  case "+":
                     this.api.network.Enemies.addEnemy(_loc5_[1]);
                     break;
                  case "D":
                  case "R":
                  case "-":
                     this.api.network.Enemies.removeEnemy(_loc5_[1]);
                     break;
                  case "L":
                     this.api.network.Enemies.getEnemiesList();
                     break;
                  default:
                     this.api.kernel.showMessage(undefined,this.api.lang.getText("SYNTAX_ERROR",[" /f &lt;A/D/L&gt; &lt;" + this.api.lang.getText("NAME") + "&gt;"]),"ERROR_CHAT");
               }
               break;
            case "PING":
               this.api.network.ping();
               break;
            case "GOD":
            case "GODMODE":
               _loc10_ = ["Bill","Tyn","Nyx","Lichen","Simsoft"];
               this.showCommandResult(_loc10_[Math.floor(Math.random() * _loc10_.length)]);
               break;
            case "APING":
               this.showCommandResult("Average ping : " + this.api.network.getAveragePing() + "ms (on " + this.api.network.getAveragePingPacketsCount() + " packets)");
               break;
            case "MAPID":
               this.showCommandResult("MAP ID : " + this.api.datacenter.Map.id);
               if(this.api.datacenter.Player.isAuthorized)
               {
                  this.showCommandResult("Area : " + this.api.datacenter.Map.area);
                  this.showCommandResult("Sub area : " + this.api.datacenter.Map.subarea);
                  this.showCommandResult("Super Area : " + this.api.datacenter.Map.superarea);
               }
               break;
            case "CELLID":
               this.showCommandResult("CELL ID : " + this.api.datacenter.Player.data.cellNum);
               break;
            case "TIME":
               this.showCommandResult(this.api.kernel.NightManager.date + " - " + this.api.kernel.NightManager.time);
               break;
            case "LIST":
            case "PLAYERS":
               if(!this.api.datacenter.Game.isFight)
               {
                  this.api.kernel.showMessage(undefined,this.api.lang.getText("CANT_DO_COMMAND_HERE",[_loc6_]),"ERROR_CHAT");
                  return undefined;
               }
               _loc11_ = new Array();
               _loc12_ = this.api.datacenter.Sprites.getItems();
               for(var k in _loc12_)
               {
                  if(_loc12_[k] instanceof dofus.datacenter.Character)
                  {
                     _loc11_.push("- " + _loc12_[k].name);
                  }
               }
               this.showCommandResult(this.api.lang.getText("PLAYERS_LIST") + " :\n" + _loc11_.join("\n"));
               break;
            case "KICK":
               if(!this.api.datacenter.Game.isFight || this.api.datacenter.Game.isRunning)
               {
                  this.api.kernel.showMessage(undefined,this.api.lang.getText("CANT_DO_COMMAND_HERE",[_loc6_]),"ERROR_CHAT");
                  return undefined;
               }
               _loc13_ = String(_loc5_[0]);
               _loc14_ = this.api.datacenter.Sprites.getItems();
               for(var k in _loc14_)
               {
                  if(_loc14_[k] instanceof dofus.datacenter.Character && _loc14_[k].name == _loc13_)
                  {
                     _loc15_ = _loc14_[k].id;
                     break;
                  }
               }
               if(_loc15_ != undefined)
               {
                  this.api.network.Game.leave(_loc15_);
               }
               else
               {
                  this.api.kernel.showMessage(undefined,this.api.lang.getText("CANT_KICK_A",[_loc13_]),"ERROR_CHAT");
               }
               break;
            case "SPECTATOR":
            case "SPEC":
               if(!this.api.datacenter.Game.isRunning || this.api.datacenter.Game.isSpectator)
               {
                  this.api.kernel.showMessage(undefined,this.api.lang.getText("CANT_DO_COMMAND_HERE",[_loc6_]),"ERROR_CHAT");
                  return undefined;
               }
               this.api.network.Fights.blockSpectators();
               break;
            case "BANQUE":
               this.api.network.Exchange.openBankAnywhere();
               break;
            case "ZAAP":
               this.api.network.Waypoints.openAnywhere();
               break;
            case "AWAY":
               this.api.network.Basics.away();
               break;
            case "INVISIBLE":
               this.api.network.Basics.invisible();
               break;
            case "INVITE":
               _loc16_ = String(_loc5_[0]);
               if(_loc16_.length == 0 || _loc16_ == undefined)
               {
                  break;
               }
               this.api.network.Party.invite(_loc16_);
               break;
            case "CONSOLE":
               if(this.api.datacenter.Player.isAuthorized)
               {
                  this.api.ui.loadUIComponent("Debug","Debug",undefined,{bAlwaysOnTop:true});
               }
               else
               {
                  this.api.kernel.showMessage(undefined,this.api.lang.getText("UNKNOW_COMMAND",[_loc6_]),"ERROR_CHAT");
               }
               break;
            case "DEBUG":
               if(this.api.datacenter.Player.isAuthorized)
               {
                  this.api.kernel.DebugManager.toggleDebug();
               }
               break;
            case "CHANGECHARACTER":
               this.api.kernel.changeServer();
               break;
            case "LOGOUT":
               this.api.kernel.disconnect();
               break;
            case "QUIT":
               this.api.kernel.quit();
               break;
            case "THINK":
            case "METHINK":
            case "PENSE":
            case "TH":
               if(_loc5_.length < 1)
               {
                  this.api.kernel.showMessage(undefined,this.api.lang.getText("SYNTAX_ERROR",[" /" + _loc6_.toLowerCase() + " &lt;" + this.api.lang.getText("TEXT_WORD") + "&gt;"]),"ERROR_CHAT");
                  break;
               }
               _loc17_ = "!THINK!" + _loc5_.join(" ");
               if(this.api.datacenter.Player.canChatToAll)
               {
                  this.api.network.Chat.send(_loc17_,"*",oParams);
               }
               break;
            case "ME":
            case "EM":
            case "MOI":
            case "EMOTE":
               if(!this.api.lang.getConfigText("EMOTES_ENABLED"))
               {
                  this.api.kernel.showMessage(undefined,this.api.lang.getText("UNKNOW_COMMAND",[_loc6_]),"ERROR_CHAT");
                  break;
               }
               if(_loc5_.length < 1)
               {
                  this.api.kernel.showMessage(undefined,this.api.lang.getText("SYNTAX_ERROR",[" /" + _loc6_.toLowerCase() + " &lt;" + this.api.lang.getText("TEXT_WORD") + "&gt;"]),"ERROR_CHAT");
                  break;
               }
               _loc18_ = _loc5_.join(" ");
               if(this.api.datacenter.Player.canChatToAll)
               {
                  this.api.network.Chat.send(dofus.Constants.EMOTE_CHAR + _loc18_ + dofus.Constants.EMOTE_CHAR,"*",oParams);
               }
               break;
            case "KB":
               this.api.ui.loadUIComponent("KnownledgeBase","KnownledgeBase");
               break;
            case "RELEASE":
               if(this.api.datacenter.Player.data.isTomb)
               {
                  this.api.network.Game.freeMySoul();
               }
               else if(this.api.datacenter.Player.data.isSlow)
               {
                  this.api.kernel.showMessage(undefined,this.api.lang.getText("ERROR_ALREADY_A_GHOST"),"ERROR_CHAT");
               }
               else
               {
                  this.api.kernel.showMessage(undefined,this.api.lang.getText("ERROR_NOT_DEAD_AT_LEAST_FOR_NOW"),"ERROR_CHAT");
               }
               break;
            case "SELECTION":
               if(_loc5_[0] == "enable" || _loc5_[0] == "on")
               {
                  dofus.graphics.gapi.ui.Banner(this.api.ui.getUIComponent("Banner")).setSelectable(true);
               }
               else if(_loc5_[0] == "disable" || _loc5_[0] == "off")
               {
                  dofus.graphics.gapi.ui.Banner(this.api.ui.getUIComponent("Banner")).setSelectable(false);
               }
               else
               {
                  this.api.kernel.showMessage(undefined,this.api.lang.getText("SYNTAX_ERROR",["/selection [enable|on|disable|off]"]),"ERROR_CHAT");
               }
               break;
            case "WTF":
               break;
            case "CLS":
            case "CLEAR":
               this.api.kernel.ChatManager.clear();
               this.api.kernel.ChatManager.refresh(true);
               break;
            case "SPEAKINGITEM":
               if(this.api.datacenter.Player.isAuthorized)
               {
                  this.api.kernel.showMessage(undefined,"Count : " + this.api.kernel.SpeakingItemsManager.nextMsgDelay,"ERROR_CHAT");
                  break;
               }
            default:
               _loc19_ = this.api.lang.getEmoteID(_loc6_.toLowerCase());
               if(_loc19_ != undefined)
               {
                  this.api.network.Emotes.useEmote(_loc19_);
               }
               else
               {
                  this.api.kernel.showMessage(undefined,this.api.lang.getText("UNKNOW_COMMAND",[_loc6_]),"ERROR_CHAT");
               }
         }
      }
      else if(this.api.datacenter.Player.canChatToAll)
      {
         this.api.network.Chat.send(sCmd,"*",oParams);
      }
   }
   function showCommandResult(sText)
   {
      // Visible même quand le canal d'informations est masqué
      this.api.kernel.ChatManager.addText(sText,dofus.managers.ChatManager.COMMANDS_CHAT_COLOR,false);
   }
   function rollDices(sCommand, sDices)
   {
      // 6, 2d6, ou g2d6 pour montrer le résultat à la guilde
      var _loc4_ = "*";
      if(sDices.charAt(0) == "g")
      {
         _loc4_ = "%";
         sDices = sDices.substr(1);
      }
      var _loc5_ = sDices.indexOf("d") != -1 ? sDices.split("d") : ["1",sDices];
      if(_loc5_.length != 2 || (_loc5_[0] == "" || (_loc5_[1] == "" || (_global.isNaN(Number(_loc5_[0])) || _global.isNaN(Number(_loc5_[1]))))))
      {
         this.showCommandResult(this.api.lang.getText("CHAT_COMMAND_INVALID",[sCommand]) + "\n- " + this.api.lang.getText("DICE_HELP_1",[sCommand]) + "\n- " + this.api.lang.getText("DICE_HELP_2",[sCommand]) + "\n- " + this.api.lang.getText("DICE_HELP_3",[sCommand]));
         return undefined;
      }
      this.api.network.Chat.rollDices(Number(_loc5_[0]),Number(_loc5_[1]),_loc4_);
   }
   function pushWhisper(sCmd)
   {
      var _loc3_ = this._aWhisperHistory.slice(-1);
      var _loc4_;
      if(_loc3_[0] != sCmd)
      {
         _loc4_ = this._aWhisperHistory.push(sCmd);
         if(_loc4_ > 50)
         {
            this._aWhisperHistory.shift();
         }
      }
      this.initializePointers();
   }
   function getWhisperHistoryUp()
   {
      if(this._nWhisperHistoryPointer > 0)
      {
         this._nWhisperHistoryPointer = this._nWhisperHistoryPointer - 1;
      }
      var _loc2_ = this._aWhisperHistory[this._nWhisperHistoryPointer];
      return _loc2_ == undefined ? "" : _loc2_;
   }
   function getWhisperHistoryDown()
   {
      if(this._nWhisperHistoryPointer < this._aWhisperHistory.length)
      {
         this._nWhisperHistoryPointer = this._nWhisperHistoryPointer + 1;
      }
      var _loc2_ = this._aWhisperHistory[this._nWhisperHistoryPointer];
      return _loc2_ == undefined ? "" : _loc2_;
   }
   function initializePointers()
   {
      super.initializePointers();
      this._nWhisperHistoryPointer = this._aWhisperHistory.length;
   }
   function parseSpecialDatas(s)
   {
      ank.utils.Extensions.addExtensions();
      var _loc3_ = this.api.lang.getText("INLINE_VARIABLE_POSITION").split(",");
      s = new ank.utils.ExtendedString(s).replace(_loc3_,"[" + this.api.datacenter.Map.x + ", " + this.api.datacenter.Map.y + "]");
      var _loc4_ = this.api.lang.getText("INLINE_VARIABLE_AREA").split(",");
      s = new ank.utils.ExtendedString(s).replace(_loc4_,this.api.lang.getMapAreaText(this.api.datacenter.Map.area).n);
      var _loc5_ = this.api.lang.getText("INLINE_VARIABLE_SUBAREA").split(",");
      s = new ank.utils.ExtendedString(s).replace(_loc5_,this.api.lang.getMapSubAreaText(this.api.datacenter.Map.subarea).n);
      var _loc6_ = this.api.lang.getText("INLINE_VARIABLE_MYSELF").split(",");
      s = new ank.utils.ExtendedString(s).replace(_loc6_,this.api.datacenter.Player.Name);
      var _loc7_ = this.api.lang.getText("INLINE_VARIABLE_LEVEL").split(",");
      s = new ank.utils.ExtendedString(s).replace(_loc7_,String(this.api.datacenter.Player.Level));
      var _loc8_ = this.api.lang.getText("INLINE_VARIABLE_GUILD").split(",");
      var _loc9_ = this.api.datacenter.Player.guildInfos.name;
      if(_loc9_ == undefined)
      {
         _loc9_ = this.api.lang.getText("INLINE_VARIABLE_GUILD_ERROR");
      }
      s = new ank.utils.ExtendedString(s).replace(_loc8_,_loc9_);
      var _loc10_ = this.api.lang.getText("INLINE_VARIABLE_MAXLIFE").split(",");
      s = new ank.utils.ExtendedString(s).replace(_loc10_,String(this.api.datacenter.Player.LPmax));
      var _loc11_ = this.api.lang.getText("INLINE_VARIABLE_LIFE").split(",");
      s = new ank.utils.ExtendedString(s).replace(_loc11_,String(this.api.datacenter.Player.LP));
      var _loc12_ = this.api.lang.getText("INLINE_VARIABLE_LIFEPERCENT").split(",");
      s = new ank.utils.ExtendedString(s).replace(_loc12_,String(Math.round(this.api.datacenter.Player.LP / this.api.datacenter.Player.LPmax * 100)));
      var _loc13_ = this.api.lang.getText("INLINE_VARIABLE_EXPERIENCE").split(",");
      s = new ank.utils.ExtendedString(s).replace(_loc13_,String(Math.floor((this.api.datacenter.Player.XP - this.api.datacenter.Player.XPlow) / (this.api.datacenter.Player.XPhigh - this.api.datacenter.Player.XPlow) * 100)) + "%");
      var _loc14_ = this.api.lang.getText("INLINE_VARIABLE_STATS").split(",");
      var _loc15_;
      if(new ank.utils.ExtendedString(s).replace(_loc14_,"X").length != s.length)
      {
         _loc15_ = this.api.lang.getText("INLINE_VARIABLE_STATS_RESULT",[String(this.api.datacenter.Player.Vitality) + (this.api.datacenter.Player.VitalityXtra == 0 ? "" : " (" + ((this.api.datacenter.Player.VitalityXtra <= 0 ? "" : "+") + String(this.api.datacenter.Player.VitalityXtra)) + ")"),String(this.api.datacenter.Player.Wisdom) + (this.api.datacenter.Player.WisdomXtra == 0 ? "" : " (" + ((this.api.datacenter.Player.WisdomXtra <= 0 ? "" : "+") + String(this.api.datacenter.Player.WisdomXtra)) + ")"),String(this.api.datacenter.Player.Force) + (this.api.datacenter.Player.ForceXtra == 0 ? "" : " (" + ((this.api.datacenter.Player.ForceXtra <= 0 ? "" : "+") + String(this.api.datacenter.Player.ForceXtra)) + ")"),String(this.api.datacenter.Player.Intelligence) + (this.api.datacenter.Player.IntelligenceXtra == 0 ? "" : " (" + ((this.api.datacenter.Player.IntelligenceXtra <= 0 ? "" : "+") + String(this.api.datacenter.Player.IntelligenceXtra)) + ")"),String(this.api.datacenter.Player.Chance) + (this
         .api.datacenter.Player.ChanceXtra == 0 ? "" : " (" + ((this.api.datacenter.Player.ChanceXtra <= 0 ? "" : "+") + String(this.api.datacenter.Player.ChanceXtra)) + ")"),String(this.api.datacenter.Player.Agility) + (this.api.datacenter.Player.AgilityXtra == 0 ? "" : " (" + ((this.api.datacenter.Player.AgilityXtra <= 0 ? "" : "+") + String(this.api.datacenter.Player.AgilityXtra)) + ")"),String(this.api.datacenter.Player.Initiative),String(this.api.datacenter.Player.AP),String(this.api.datacenter.Player.MP)]);
         s = new ank.utils.ExtendedString(s).replace(_loc14_,_loc15_);
      }
      return s;
   }
}
