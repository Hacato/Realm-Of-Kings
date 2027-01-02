--Mystic Fauna Incorporation
Duel.LoadScript("mystic-fauna-utility.lua")
local s,id=GetID();local m=MysticFauna
function s.initial_effect(c)
 m.reg(c,EFFECT_TYPE_ACTIVATE,EVENT_FREE_CHAIN)
 m.reg(c,EFFECT_TYPE_IGNITION,nil,LOCATION_SZONE,0,CATEGORY_TODECK|CATEGORY_DRAW,nil,{1,id},nil,nil,s.tg,s.op)
 m.field(c,EFFECT_EXTRA_SUMMON_COUNT,LOCATION_SZONE,LOCATION_HAND|LOCATION_MZONE,0,aux.TargetBoolFunction(m.mon)):SetDescription(aux.Stringid(id,1))
end
s.listed_series={0x40a}
function s.f(c) return m.mon(c) and c:IsAbleToDeck() end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsPlayerCanDraw(tp,1) and Duel.IsExistingMatchingCard(aux.NecroValleyFilter(s.f),tp,LOCATION_GRAVE,0,1,nil) end;Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,1,tp,LOCATION_GRAVE);Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1) end
function s.op(e,tp)
 if not e:GetHandler():IsRelateToEffect(e) then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK);local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.f),tp,LOCATION_GRAVE,0,1,1,nil)
 if #g>0 and Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)>0 then Duel.Draw(tp,1,REASON_EFFECT) end
end
