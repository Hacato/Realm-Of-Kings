--Psybernated Agent Katherine
Duel.LoadScript("psyber-utility.lua")
local s,id=GetID()
local p=Psyber
function s.initial_effect(c)
 Pendulum.AddProcedure(c);p.scale(c)
 p.effect(c,1,EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O,EVENT_REMOVE,LOCATION_PZONE,{id,0},CATEGORY_SPECIAL_SUMMON,EFFECT_FLAG_DELAY,s.pcon,nil,p.selft,p.selfop)
 p.effect(c,0,EFFECT_TYPE_QUICK_O,EVENT_CHAINING,LOCATION_MZONE,1,CATEGORY_REMOVE,nil,s.con,nil,s.tg,s.op)
 p.effect(c,2,EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_F,EVENT_REMOVE,nil,nil,CATEGORY_DAMAGE,EFFECT_FLAG_DELAY,nil,nil,s.dtg,s.dop)
end
function s.pcon(e,tp,eg)
 return eg:IsExists(function(c) return c:IsFaceup() and c:IsRace(RACE_PSYCHIC) and c:IsOwner(tp) end,1,nil)
end
function s.chainfilter(c,tp) return c:IsControler(tp) and c:IsLocation(LOCATION_MZONE) and p.face(c) and c:IsAbleToRemove() end
function s.con(e,tp,eg,ep,ev,re)
 if not re:IsHasProperty(EFFECT_FLAG_CARD_TARGET) then return false end
 local g=Duel.GetChainInfo(ev,CHAININFO_TARGET_CARDS)
 return g and g:IsExists(s.chainfilter,1,nil,tp)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 local g=Duel.GetChainInfo(ev,CHAININFO_TARGET_CARDS)
 if chk==0 then return g and g:IsExists(s.chainfilter,1,nil,tp) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
 local sg=g:FilterSelect(tp,s.chainfilter,1,1,nil,tp)
 Duel.SetTargetCard(sg)
 Duel.SetOperationInfo(0,CATEGORY_REMOVE,sg,1,0,0)
end
function s.op(e,tp)
 local g=Duel.GetChainInfo(0,CHAININFO_TARGET_CARDS)
 if not g then return end
 g=g:Filter(function(c) return c:IsRelateToEffect(e) and s.chainfilter(c,tp) end,nil)
 p.temp(e:GetHandler(),g,tp,PHASE_END)
end
function s.dtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 Duel.SetTargetPlayer(1-tp);Duel.SetTargetParam(500);Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,500)
end
function s.dop() local pl,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM);Duel.Damage(pl,d,REASON_EFFECT) end
