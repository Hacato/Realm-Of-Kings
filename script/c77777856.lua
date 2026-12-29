--Mystic Fauna Jaglider
Duel.LoadScript("mystic-fauna-utility.lua")
local s,id=GetID();local m=MysticFauna
function s.initial_effect(c)
 m.xyz(c,function(c) return c:IsType(TYPE_SYNCHRO) end)
 m.single(c,EFFECT_INDESTRUCTABLE_BATTLE,1,LOCATION_MZONE)
 m.single(c,EFFECT_INDESTRUCTABLE_EFFECT,function(e,re) return re:IsSpellTrapEffect() end,LOCATION_MZONE)
 local f=function(e,c) return c:IsFaceup() and (c:IsLevelAbove(4) or c:IsRankAbove(4)) end
 m.field(c,EFFECT_DISABLE,LOCATION_MZONE,LOCATION_MZONE,LOCATION_MZONE,f,1)
 m.field(c,EFFECT_DISABLE_EFFECT,LOCATION_MZONE,LOCATION_MZONE,LOCATION_MZONE,f,1)
 m.reg(c,EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_F,EVENT_PHASE|PHASE_STANDBY,LOCATION_MZONE,0,CATEGORY_DAMAGE,nil,1,nil,nil,nil,function(e,tp)
 local p=Duel.GetTurnPlayer();local n=0
 for tc in aux.Next(Duel.GetMatchingGroup(Card.IsFaceup,p,LOCATION_MZONE,0,nil)) do n=n+tc:GetLevel()+tc:GetRank() end
 Duel.Damage(p,100*n,REASON_EFFECT)
 end)
 m.reg(c,EFFECT_TYPE_IGNITION,nil,LOCATION_MZONE,1,CATEGORY_SPECIAL_SUMMON,nil,nil,nil,function(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return e:GetHandler():GetFlagEffect(id)==0 and m.detach(e,tp,eg,ep,ev,re,r,rp,0) end
 e:GetHandler():RegisterFlagEffect(id,RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END,0,1);m.detach(e,tp,eg,ep,ev,re,r,rp,1)
 end,m.sptg(LOCATION_HAND|LOCATION_GRAVE,m.mon),m.spop(LOCATION_HAND|LOCATION_GRAVE,m.mon))
end
s.listed_series={0x40a}
