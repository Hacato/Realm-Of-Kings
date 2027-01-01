--Fancy HERO Aira Wingdom
local s,id=GetID()
function s.initial_effect(c)
 c:EnableReviveLimit()
 Fusion.AddProcMix(c,true,true,aux.FilterBoolFunction(Card.IsSetCard,0x9008),aux.FilterBoolFunction(Card.IsAttribute,ATTRIBUTE_WIND))
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_SINGLE)
 e:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
 e:SetCode(EFFECT_SPSUMMON_CONDITION)
 e:SetValue(aux.fuslimit)
 c:RegisterEffect(e)
 local e2=Effect.CreateEffect(c)
 e2:SetDescription(aux.Stringid(id,0))
 e2:SetCategory(CATEGORY_DESTROY)
 e2:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
 e2:SetCode(EVENT_SPSUMMON_SUCCESS)
 e2:SetProperty(EFFECT_FLAG_DELAY)
 e2:SetCondition(s.con)
 e2:SetCost(s.cost)
 e2:SetTarget(s.tg)
 e2:SetOperation(s.op)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetDescription(aux.Stringid(id,1))
 e3:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_CONTINUOUS)
 e3:SetCode(EVENT_PRE_DAMAGE_CALCULATE)
 e3:SetCondition(function(e) local c=e:GetHandler();local tc=c:GetBattleTarget() return Duel.GetAttacker()==c and tc and tc:IsFaceup() and not tc:IsType(TYPE_LINK) end)
 e3:SetOperation(s.swap)
 c:RegisterEffect(e3)
end
s.listed_series={0x9008}
function s.con(e,tp)
 return e:GetHandler():IsSummonType(SUMMON_TYPE_FUSION) and (not Duel.IsTurnPlayer(tp) or Duel.GetCurrentPhase()<PHASE_BATTLE_START)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 if Duel.IsTurnPlayer(tp) then Duel.SkipPhase(tp,PHASE_BATTLE,RESET_PHASE|PHASE_END,1) end
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 local g=Duel.GetMatchingGroup(aux.TRUE,tp,LOCATION_SZONE|LOCATION_FZONE,LOCATION_SZONE|LOCATION_FZONE,nil)
 if chk==0 then return #g>0 end
 Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,#g,0,0)
end
function s.op(e,tp)
 Duel.Destroy(Duel.GetMatchingGroup(aux.TRUE,tp,LOCATION_SZONE|LOCATION_FZONE,LOCATION_SZONE|LOCATION_FZONE,nil),REASON_EFFECT)
end
function s.swap(e,tp)
 local tc=e:GetHandler():GetBattleTarget()
 if tc and tc:IsRelateToBattle() and tc:IsFaceup() and not tc:IsType(TYPE_LINK) then
  local e1=Effect.CreateEffect(e:GetHandler())
  e1:SetType(EFFECT_TYPE_SINGLE)
  e1:SetCode(EFFECT_SWAP_AD)
  e1:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_DAMAGE)
  tc:RegisterEffect(e1)
 end
end
