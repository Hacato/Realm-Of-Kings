--Fancy HERO Candy Bittersweet — verified original wiki card
local s,id=GetID()
local MAID=800000378
s.material={800000380,800000381}
s.listed_names={MAID,800000380,800000381}
function s.initial_effect(c)
 c:EnableReviveLimit()
 Fusion.AddProcMix(c,true,true,800000380,800000381)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_SINGLE)
 e:SetProperty(EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_UNCOPYABLE)
 e:SetCode(EFFECT_SPSUMMON_CONDITION)
 e:SetValue(function(e,se,sp,st) return not e:GetHandler():IsLocation(LOCATION_EXTRA) or (se and se:GetHandler():IsCode(MAID) and (st&SUMMON_TYPE_FUSION)==SUMMON_TYPE_FUSION) end)
 c:RegisterEffect(e)
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetCode(EFFECT_ADD_ATTRIBUTE)
 e1:SetValue(ATTRIBUTE_DARK)
 c:RegisterEffect(e1)
 local e2=e1:Clone()
 e2:SetCode(EFFECT_ADD_RACE)
 e2:SetValue(RACE_FIEND)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetDescription(aux.Stringid(id,0))
 e3:SetCategory(CATEGORY_DESTROY|CATEGORY_DAMAGE|CATEGORY_RECOVER)
 e3:SetType(EFFECT_TYPE_QUICK_O)
 e3:SetCode(EVENT_FREE_CHAIN)
 e3:SetRange(LOCATION_MZONE)
 e3:SetHintTiming(0,TIMING_BATTLE_START|TIMING_BATTLE_END)
 e3:SetCondition(function(e,tp) return Duel.IsTurnPlayer(1-tp) and Duel.IsBattlePhase() end)
 e3:SetCost(Cost.SelfTribute)
 e3:SetTarget(s.target)
 e3:SetOperation(s.operation)
 c:RegisterEffect(e3)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
 local g=Duel.GetMatchingGroup(Card.IsPosition,tp,0,LOCATION_MZONE,nil,POS_FACEUP_ATTACK)
 if chk==0 then return #g>0 end
 Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,#g,0,0)
 local sum=g:GetSum(Card.GetAttack)
 Duel.SetOperationInfo(0,CATEGORY_DAMAGE,nil,0,1-tp,sum)
 Duel.SetOperationInfo(0,CATEGORY_RECOVER,nil,0,tp,sum)
end
function s.operation(e,tp,eg,ep,ev,re,r,rp)
 local g=Duel.GetMatchingGroup(Card.IsPosition,tp,0,LOCATION_MZONE,nil,POS_FACEUP_ATTACK)
 local atk={}
 for tc in g:Iter() do atk[tc]=math.max(0,tc:GetAttack()) end
 if #g>0 and Duel.Destroy(g,REASON_EFFECT)>0 then
  local sum=0
  for tc in Duel.GetOperatedGroup():Iter() do
   if tc:IsReason(REASON_DESTROY) and atk[tc] then sum=sum+atk[tc] end
  end
  if sum>0 then
   Duel.Damage(1-tp,sum,REASON_EFFECT,true)
   Duel.Recover(tp,sum,REASON_EFFECT,true)
   Duel.RDComplete()
  end
 end
end
