local s,id=GetID()
Duel.LoadScript("witchcrafter_legacy.lua")
local W=WitchLegacy
s.listed_series={W.SET,W.RUM,W.RDM}
function s.initial_effect(c)
 W.xyzbase(c,6,2,aux.FilterBoolFunctionEx(Card.IsRace,RACE_SPELLCASTER));W.place(c)
 W.effect(c,EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS,EVENT_PHASE|PHASE_STANDBY,LOCATION_PZONE,nil,true,nil,function(e,tp) for tc in Duel.GetMatchingGroup(Card.IsFaceup,tp,LOCATION_MZONE,0,nil):Iter() do W.single(tc,EFFECT_UPDATE_DEFENSE,200,nil,W.RESET) end end,function(e,tp) return Duel.GetTurnPlayer()==tp end)
 W.single(c,EFFECT_UPDATE_DEFENSE,function()return c:GetOverlayCount()*100 end)
 W.field(c,EFFECT_INDESTRUCTABLE_EFFECT,LOCATION_MZONE,LOCATION_ONFIELD,0,aux.indoval,function(e,tc) return tc:IsFaceup() and W.card(tc) end)
 for _,code in ipairs({EFFECT_CANNOT_DISABLE_SUMMON,EFFECT_CANNOT_DISABLE_SPSUMMON,EFFECT_CANNOT_DISABLE_FLIP_SUMMON}) do W.field(c,code,LOCATION_MZONE,LOCATION_MZONE,LOCATION_MZONE,1,function(e,tc) return W.mon(tc) end) end
 W.field(c,EFFECT_CANNOT_ACTIVATE,LOCATION_MZONE,1,1,function(e,re,tp) local ce=Duel.GetChainInfo(0,CHAININFO_TRIGGERING_EFFECT);return ce and ce:IsHasType(EFFECT_TYPE_ACTIVATE) and W.rankspell(ce:GetHandler()) end,nil,EFFECT_FLAG_PLAYER_TARGET)
 local f=aux.FaceupFilter(W.mon)
 W.effect(c,EFFECT_TYPE_QUICK_O,EVENT_FREE_CHAIN,LOCATION_MZONE,nil,true,function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsExistingTarget(f,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end;Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET);Duel.SelectTarget(tp,f,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil) end,function(e,tp) local tc=Duel.GetFirstTarget();if tc and tc:IsRelateToEffect(e) then W.single(tc,EFFECT_UPDATE_DEFENSE,1000,nil,W.ENDRESET) end end,nil,Cost.DetachFromSelf(1),CATEGORY_DEFCHANGE,EFFECT_FLAG_CARD_TARGET)
end
