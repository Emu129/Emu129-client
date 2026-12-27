// Les repères d'une même case de la carte, comme dans Dofus Retro (EMU129-141) : une seule infobulle les nomme tous, et
// au survol ils s'écartent en cercle pour qu'on les voie tous.
class dofus.graphics.gapi.controls.HintCluster
{
   var _aHints;
   var _bOver;
   var _gapi;
   var _mcTarget;
   var _nCenterX;
   var _nCenterY;
   var _nProgress;
   var _nRadius;
   static var SPREAD_RATIO = 0.8;
   static var SPREAD_DURATION = 250;
   static var OVERSHOOT = 1.70158;
   // aHints : les clips des repères, avec leur oHint ; mcTarget : un clip vide au centre de la case, qui recevra la souris
   function HintCluster(gapi, aHints, mcTarget, nWidth, nHeight)
   {
      this._gapi = gapi;
      this._aHints = aHints;
      this._mcTarget = mcTarget;
      this._nCenterX = mcTarget._x;
      this._nCenterY = mcTarget._y;
      this._nRadius = SPREAD_RATIO * Math.min(nWidth,nHeight);
      this._nProgress = 0;
      this._bOver = false;
      mcTarget.beginFill(0,0);
      mcTarget.moveTo((- nWidth) / 2,(- nHeight) / 2);
      mcTarget.lineTo(nWidth / 2,(- nHeight) / 2);
      mcTarget.lineTo(nWidth / 2,nHeight / 2);
      mcTarget.lineTo((- nWidth) / 2,nHeight / 2);
      mcTarget.lineTo((- nWidth) / 2,(- nHeight) / 2);
      mcTarget.endFill();
      var i = 0;
      while(i < aHints.length)
      {
         aHints[i].enabled = false;
         i = i + 1;
      }
      var oCluster = this;
      mcTarget.onRollOver = mcTarget.onDragOver = function()
      {
         oCluster.over();
      };
      mcTarget.onRollOut = mcTarget.onDragOut = mcTarget.onReleaseOutside = function()
      {
         oCluster.out();
      };
   }
   // Range les repères par case : un tableau de clips pour chaque case où il y en a
   static function groupByCell(aHints)
   {
      var oCells = {};
      var i = 0;
      while(i < aHints.length)
      {
         var sCell = aHints[i].oHint.x + "_" + aHints[i].oHint.y;
         if(oCells[sCell] == undefined)
         {
            oCells[sCell] = [];
         }
         oCells[sCell].push(aHints[i]);
         i = i + 1;
      }
      return oCells;
   }
   // Ajoute à aHints les clips de repères d'un calque
   static function collect(mcLayer, aHints)
   {
      for(var sName in mcLayer)
      {
         if(sName.indexOf("clipByCoord_") != 0 && mcLayer[sName].oHint != undefined)
         {
            aHints.push(mcLayer[sName]);
         }
      }
   }
   static function destroyAll(aClusters)
   {
      var i = 0;
      while(i < aClusters.length)
      {
         aClusters[i].destroy();
         i = i + 1;
      }
   }
   function over()
   {
      if(this._bOver)
      {
         return undefined;
      }
      this._bOver = true;
      var aNames = [];
      var i = 0;
      while(i < this._aHints.length)
      {
         aNames.push(this._aHints[i].oHint.name);
         i = i + 1;
      }
      this._gapi.showTooltip(this._aHints[0].oHint.coordinates + " " + aNames.join(",\n"),this._mcTarget,-20 - 12 * (aNames.length - 1),{bXLimit:false,bYLimit:false});
      this.animate();
   }
   function out()
   {
      if(!this._bOver)
      {
         return undefined;
      }
      this._bOver = false;
      this._gapi.hideTooltip();
      this.animate();
   }
   function animate()
   {
      if(this._aHints.length < 2)
      {
         return undefined;
      }
      var oCluster = this;
      var nLast = getTimer();
      this._mcTarget.onEnterFrame = function()
      {
         var nNow = getTimer();
         oCluster.step(nNow - nLast);
         nLast = nNow;
      };
   }
   function step(nElapsed)
   {
      var nDelta = nElapsed / SPREAD_DURATION;
      this._nProgress = Math.max(0,Math.min(1,this._nProgress + (!this._bOver ? - nDelta : nDelta)));
      if(this._nProgress == (!this._bOver ? 0 : 1))
      {
         delete this._mcTarget.onEnterFrame;
      }
      this.spread(this._nProgress);
   }
   function spread(nProgress)
   {
      var nRadius = this._nRadius * (!this._bOver ? nProgress * nProgress : this.easeOutBack(nProgress));
      var i = 0;
      while(i < this._aHints.length)
      {
         var nAngle = Math.PI + i * 2 * Math.PI / this._aHints.length;
         this._aHints[i]._x = this._nCenterX + Math.cos(nAngle) * nRadius;
         this._aHints[i]._y = this._nCenterY + Math.sin(nAngle) * nRadius;
         i = i + 1;
      }
   }
   // Dépasse un peu le but avant d'y revenir
   function easeOutBack(nProgress)
   {
      var t = nProgress - 1;
      return t * t * ((OVERSHOOT + 1) * t + OVERSHOOT) + 1;
   }
   function destroy()
   {
      if(this._bOver)
      {
         this._gapi.hideTooltip();
      }
      var i = 0;
      while(i < this._aHints.length)
      {
         this._aHints[i]._x = this._nCenterX;
         this._aHints[i]._y = this._nCenterY;
         i = i + 1;
      }
      this._mcTarget.removeMovieClip();
   }
}
