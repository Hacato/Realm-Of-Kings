--Guardian Spirit of the Mystic Fauna
Duel.LoadScript("mystic-fauna-utility.lua")
local s,id=GetID();local m=MysticFauna
function s.initial_effect(c)
 m.reg(c,EFFECT_TYPE_ACTIVATE,EVENT_CHAINING,nil,0,CATEGORY_NEGATE|CATEGORY_DESTROY,nil,nil,function(e,tp,eg,ep,ev,re,r,rp) return Duel.IsChainDisablable(ev) and Duel.IsExistingMatchingCard(m.face,tp,LOCATION_MZONE,0,1,nil) end,nil,s.tg,s.op)
 m.reg(c,EFFECT_TYPE_ACTIVATE,EVENT_SPSUMMON,nil,0,CATEGORY_DISABLE_SUMMON|CATEGORY_DESTROY,nil,nil,function(e,tp,eg,ep) return ep==1-tp and Duel.GetCurrentChain()==0 and Duel.IsExistingMatchingCard(m.face,tp,LOCATION_MZONE,0,1,nil) end,nil,function(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return true end;Duel.SetOperationInfo(0,CATEGORY_DISABLE_SUMMON,eg,#eg,0,0);Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,#eg,0,0) end,function(e,tp,eg) Duel.NegateSummon(eg);Duel.Destroy(eg,REASON_EFFECT) end)
end
s.listed_series={0x40a}
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk) if chk==0 then return true end;Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0);if re:GetHandler():IsDestructable() and re:GetHandler():IsRelateToEffect(re) then Duel.SetOperationInfo(0,CATEGORY_DESTROY,eg,1,0,0) end end
function s.op(e,tp,eg,ep,ev,re,r,rp) if Duel.NegateEffect(ev) and re:GetHandler():IsRelateToEffect(re) then Duel.Destroy(re:GetHandler(),REASON_EFFECT) end end
