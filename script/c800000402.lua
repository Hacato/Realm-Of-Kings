--Fancy HERO Stella Magmarie
local s,id=GetID()
function s.initial_effect(c)
 c:EnableReviveLimit()
 Fusion.AddProcMix(c,true,true,800000385,800000379)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_SINGLE)
 e:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
 e:SetCode(EFFECT_SPSUMMON_CONDITION)
 e:SetValue(aux.fuslimit)
 c:RegisterEffect(e)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,0))
 e2:SetCategory(CATEGORY_RECOVER)
 e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_F)
 e2:SetCode(EVENT_BATTLE_DESTROYING)
 e2:SetCondition(function(e) local tc=e:GetHandler():GetBattleTarget() return tc and tc:IsLocation(LOCATION_GRAVE) end)
 e2:SetTarget(s.rectg)
 e2:SetOperation(function(e,tp) local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM) Duel.Recover(p,d,REASON_EFFECT) end)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetDescription(aux.Stringid(id,1))
 e3:SetCategory(CATEGORY_TODECK+CATEGORY_SPECIAL_SUMMON+CATEGORY_TOKEN)
 e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
 e3:SetCode(EVENT_BATTLE_DESTROYED)
 e3:SetCondition(function(e) return e:GetHandler():IsLocation(LOCATION_GRAVE) end)
 e3:SetCost(s.cost)
 e3:SetTarget(s.tg)
 e3:SetOperation(s.op)
 c:RegisterEffect(e3)
end
s.listed_names={800000385,800000379,800000407}
s.listed_series={0x9008}
function s.rectg(e,tp,eg,ep,ev,re,r,rp,chk)
 local tc=e:GetHandler():GetBattleTarget()
 if chk==0 then return tc and tc:GetPreviousAttackOnField()>0 end
 local d=tc:GetPreviousAttackOnField()
 Duel.SetTargetPlayer(tp)
 Duel.SetTargetParam(d)
 Duel.SetOperationInfo(0,CATEGORY_RECOVER,nil,0,tp,d)
end
function s.filter(c)
 return c:IsSetCard(0x9008) and c:IsAbleToDeckAsCost()
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_GRAVE,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
 local g=Duel.SelectMatchingCard(tp,s.filter,tp,LOCATION_GRAVE,0,1,1,nil)
 Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>=2 and not Duel.IsPlayerAffectedByEffect(tp,CARD_BLUEEYES_SPIRIT) and Duel.IsPlayerCanSpecialSummonMonster(tp,800000407,0,TYPES_TOKEN,1000,1000,3,RACE_AQUA,ATTRIBUTE_WATER) end
 Duel.SetOperationInfo(0,CATEGORY_TOKEN,nil,2,tp,0)
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,2,tp,0)
end
function s.op(e,tp)
 if Duel.GetLocationCount(tp,LOCATION_MZONE)<2 or Duel.IsPlayerAffectedByEffect(tp,CARD_BLUEEYES_SPIRIT) or not Duel.IsPlayerCanSpecialSummonMonster(tp,800000407,0,TYPES_TOKEN,1000,1000,3,RACE_AQUA,ATTRIBUTE_WATER) then return end
 for i=1,2 do
  local token=Duel.CreateToken(tp,800000407)
  Duel.SpecialSummonStep(token,0,tp,tp,false,false,POS_FACEUP)
 end
 Duel.SpecialSummonComplete()
end
