// Le jeu compte partout en coordonnées de sa racine : souris (_root._xmouse), localToGlobal, hitTest… Flash donne ces deux
// derniers en coordonnées de la scène, ce qui revient au même tant que la racine n'est ni déplacée ni réduite. L'affichage
// 16/9 fait les deux (EMU129-256) : une fois « install » appelé, les trois méthodes comptent aussi depuis la racine.
class ank.utils.RootCoordinates
{
   static var _bInstalled = false;
   static function install()
   {
      if(_bInstalled)
      {
         return undefined;
      }
      _bInstalled = true;
      var mcRoot = _root;
      var oPrototype = MovieClip.prototype;
      var fLocalToGlobal = oPrototype.localToGlobal;
      var fGlobalToLocal = oPrototype.globalToLocal;
      var fHitTest = oPrototype.hitTest;
      oPrototype.localToGlobal = function(oPoint)
      {
         fLocalToGlobal.call(this,oPoint);
         fGlobalToLocal.call(mcRoot,oPoint);
      };
      oPrototype.globalToLocal = function(oPoint)
      {
         fLocalToGlobal.call(mcRoot,oPoint);
         fGlobalToLocal.call(this,oPoint);
      };
      oPrototype.hitTest = function(xOrTarget, nY, bShape)
      {
         if(arguments.length < 2)
         {
            return fHitTest.call(this,xOrTarget);
         }
         var oPoint = {x:xOrTarget,y:nY};
         fLocalToGlobal.call(mcRoot,oPoint);
         return fHitTest.call(this,oPoint.x,oPoint.y,bShape == true);
      };
      // Invisibles dans « for..in », comme les méthodes d'origine
      _global.ASSetPropFlags(oPrototype,"localToGlobal,globalToLocal,hitTest",1);
   }
}
