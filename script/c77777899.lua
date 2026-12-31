local s,id=GetID()
Duel.LoadScript("witchcrafter_legacy.lua")
local W=WitchLegacy
s.listed_series={W.SET,W.RUM,W.RDM}
function s.initial_effect(c)
 W.effect(c,EFFECT_TYPE_ACTIVATE,EVENT_FREE_CHAIN)
 W.effect(c,EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS,EVENT_CHAINING,LOCATION_SZONE,nil,true,nil,function(e,tp) Duel.Draw(tp,1,REASON_EFFECT) end,function(e,tp,eg,ep,ev,re) return re:IsHasType(EFFECT_TYPE_ACTIVATE) and W.rankspell(re:GetHandler()) end,nil,CATEGORY_DRAW)
 W.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_SZONE,nil,true,function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsExistingTarget(aux.FaceupFilter(W.xyz),tp,LOCATION_MZONE,0,1,nil) end;Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET);Duel.SelectTarget(tp,aux.FaceupFilter(W.xyz),tp,LOCATION_MZONE,0,1,1,nil) end,function(e,tp) local tc=Duel.GetFirstTarget();if tc and tc:IsRelateToEffect(e) then W.single(tc,EFFECT_XYZ_LEVEL,function(e,x) return x:GetRank() end,nil,W.ENDRESET) end end,nil,nil,nil,EFFECT_FLAG_CARD_TARGET)
 local tg,op=W.search(W.mon,LOCATION_EXTRA);W.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_SZONE,nil,true,tg,op,nil,nil,CATEGORY_TOHAND)
 W.effect(c,EFFECT_TYPE_IGNITION,nil,LOCATION_SZONE,nil,true,function(e,tp,eg,ep,ev,re,r,rp,chk) local f=function(tc) return W.xyz(tc) and tc:IsAbleToExtra() end;if chk==0 then return Duel.IsExistingTarget(aux.NecroValleyFilter(f),tp,LOCATION_GRAVE,0,1,nil) end;Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK);Duel.SelectTarget(tp,aux.NecroValleyFilter(f),tp,LOCATION_GRAVE,0,1,1,nil) end,function(e,tp) local tc=Duel.GetFirstTarget();if tc and tc:IsRelateToEffect(e) then Duel.SendtoDeck(tc,nil,SEQ_DECKSHUFFLE,REASON_EFFECT) end end,nil,nil,CATEGORY_TODECK,EFFECT_FLAG_CARD_TARGET)
 W.effect(c,EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O,EVENT_DESTROYED,nil,nil,nil,function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsPlayerCanDraw(tp,1) end end,function(e,tp) Duel.Draw(tp,1,REASON_EFFECT) end,function(e,tp,eg,ep,ev,re,r,rp) return rp==1-tp and c:IsReason(REASON_EFFECT) end,nil,CATEGORY_DRAW,EFFECT_FLAG_DELAY)
end
