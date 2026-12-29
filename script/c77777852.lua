--Mystic Fauna Unicorn
Duel.LoadScript("mystic-fauna-utility.lua")
local s,id=GetID();local m=MysticFauna
function s.initial_effect(c)
 m.syn(c,nil)
 m.reg(c,EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O,EVENT_SPSUMMON_SUCCESS,nil,0,CATEGORY_TODECK,EFFECT_FLAG_DELAY,nil,m.syncon,nil,s.tg,s.op)
 m.single(c,EFFECT_DIRECT_ATTACK,1,LOCATION_MZONE)
end
s.listed_series={0x40a}
function s.f(c) return m.mon(c) and not c:IsType(TYPE_TUNER) and (not c:IsLocation(LOCATION_MZONE) or c:IsFaceup()) and c:IsAbleToDeck() end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return Duel.IsExistingMatchingCard(s.f,tp,LOCATION_HAND|LOCATION_MZONE,0,1,nil) end;Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,1,tp,LOCATION_HAND|LOCATION_MZONE) end
function s.op(e,tp)
 local g=Duel.GetMatchingGroup(s.f,tp,LOCATION_HAND|LOCATION_MZONE,0,nil);if #g==0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK);local sg=g:Select(tp,1,#g,nil);Duel.SendtoDeck(sg,nil,SEQ_DECKSHUFFLE,REASON_EFFECT)
end
