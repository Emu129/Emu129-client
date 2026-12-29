// Textes des saisons Temporis (EMU129-347). Sur un serveur Temporis, ce que les saisons ajoutent se lit par-dessus les
// textes du jeu. Tout reste en mémoire : le cache des textes, commun à tous les serveurs, ne change pas.
class dofus.managers.SeasonTextsManager
{
   var _aServers;
   var _oApi;
   var _oLayers;
   var _oOwner;
   var _oTexts;
   var _fnNext;
   var _aParams;
   // Type des serveurs Temporis dans les textes du client Retro
   static var TEMPORIS_TYPE = 6;
   static var FILE = "temporis/lang/swf/season_";
   // Variables que tout fichier de textes contient, sans être des textes
   static var IGNORED = {VERSION:true,FILE_BEGIN:true,FILE_END:true};
   function SeasonTextsManager(oApi)
   {
      this._oApi = oApi;
   }
   // Appelle fnNext une fois prêts les textes de ce serveur. Un fichier introuvable n'empêche pas de jouer.
   function prepare(nServerID, oOwner, fnNext, aParams)
   {
      this._oOwner = oOwner;
      this._fnNext = fnNext;
      this._aParams = aParams;
      delete this._oTexts;
      if(this._oApi.lang.getServerInfos(nServerID).t != TEMPORIS_TYPE)
      {
         this.finish();
         return undefined;
      }
      this._aServers = [];
      var aServers = _global.CONFIG.dataServers;
      var i = 0;
      while(i < aServers.length)
      {
         if(aServers[i].type != "local")
         {
            this._aServers.push(aServers[i]);
         }
         i = i + 1;
      }
      this._aServers.sortOn("priority",Array.NUMERIC);
      this.loadNext();
   }
   function loadNext()
   {
      if(this._aServers.length == 0)
      {
         this.finish();
         return undefined;
      }
      var ref = this;
      var oListener = {};
      oListener.onLoadInit = function(mc)
      {
         ref.read(mc);
         mc.removeMovieClip();
         ref.finish();
      };
      oListener.onLoadError = function(mc)
      {
         mc.removeMovieClip();
         ref.loadNext();
      };
      var mcContainer = dofus.DofusCore.getInstance().getTemporaryContainer();
      var mcFile = mcContainer.createEmptyMovieClip("_mcSeasonTexts",mcContainer.getNextHighestDepth());
      var mclLoader = new MovieClipLoader();
      mclLoader.addListener(oListener);
      mclLoader.loadClip(this._aServers.pop().url + FILE + _global.CONFIG.language + ".swf?" + Math.random(),mcFile);
   }
   function read(mc)
   {
      this._oTexts = {};
      this._oLayers = {};
      for(var sKey in mc)
      {
         if(!IGNORED[sKey])
         {
            this._oTexts[sKey] = mc[sKey];
         }
      }
   }
   function finish()
   {
      var fnNext = this._fnNext;
      delete this._fnNext;
      fnNext.apply(this._oOwner,this._aParams);
   }
   // vValue : ce que disent les textes du jeu
   function complete(sKey, vValue)
   {
      if(this._oTexts[sKey] == undefined)
      {
         return vValue;
      }
      if(this._oLayers[sKey] == undefined)
      {
         this._oLayers[sKey] = lay(vValue,this._oTexts[sKey]);
      }
      return this._oLayers[sKey];
   }
   // Les tables (I, I.u) se complètent ; une entrée, qui a un numéro (I.u[7043]), remplace celle du jeu en entier.
   static function lay(vBase, vAdded)
   {
      if(vBase == undefined || typeof vAdded != "object" || vAdded instanceof Array)
      {
         return vAdded;
      }
      // Le reste se lit dans la table du jeu, sans la copier
      var oLayer = {};
      oLayer.__proto__ = vBase;
      for(var sKey in vAdded)
      {
         oLayer[sKey] = _global.isNaN(Number(sKey)) ? lay(vBase[sKey],vAdded[sKey]) : vAdded[sKey];
      }
      return oLayer;
   }
}
