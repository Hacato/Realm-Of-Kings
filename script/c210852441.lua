--Red-Eyes Roulette Spider
local s,id=GetID()
local SET=0x3b
function s.initial_effect(c)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_CHAINING)
 e:SetCategory(CATEGORY_DICE)
 e:SetCondition(function(e,tp,eg,ep,ev,re) return re:IsMonsterEffect() and Duel.GetChainInfo(ev,CHAININFO_TRIGGERING_LOCATION)==LOCATION_MZONE end)
 e:SetTarget(s.tg)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_QUICK_O)
 e2:SetRange(LOCATION_GRAVE)
 e2:SetCode(EVENT_FREE_CHAIN)
 e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e2:SetCountLimit(1,id)
 e2:SetCost(Cost.Discard())
 e2:SetTarget(s.sptg)
 e2:SetOperation(s.spop)
 c:RegisterEffect(e2)
end
s.roll_dice=true
s.listed_series={SET}
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 Duel.SetOperationInfo(0,CATEGORY_DICE,nil,0,tp,1)
end
function s.op(e,tp,eg,ep,ev,re,r,rp)
 local d=Duel.TossDice(tp,1)
 Duel.ChangeTargetCard(ev,Group.CreateGroup())
 Duel.ChangeChainOperation(ev,s.repop[d])
end
-- Native replaced-operation context is the original effect's controller and handler.
s.repop={
 function(e,tp) Duel.SetLP(1-tp,Duel.GetLP(1-tp)//2) end,
 function(e,tp) Duel.Damage(1-tp,math.max(0,e:GetHandler():GetAttack()),REASON_EFFECT) end,
 function(e,tp)
  Duel.Hint(HINT_SELECTMSG,1-tp,HINTMSG_DESTROY)
  local g=Duel.SelectMatchingCard(1-tp,Card.IsDestructable,1-tp,LOCATION_MZONE,0,1,1,nil)
  if #g>0 then Duel.Destroy(g,REASON_EFFECT) end
 end,
 function(e,tp)
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
  local g=Duel.SelectMatchingCard(tp,Card.IsDestructable,tp,LOCATION_MZONE,0,1,1,e:GetHandler())
  if #g>0 then Duel.Destroy(g,REASON_EFFECT) end
 end,
 function(e,tp) Duel.Damage(tp,math.max(0,e:GetHandler():GetAttack()),REASON_EFFECT) end,
 function(e,tp) Duel.Destroy(e:GetHandler(),REASON_EFFECT) end
}
function s.filter(c,tp)
 return c:IsFaceup() and c:IsSetCard(SET) and c:HasLevel() and c:GetOriginalLevel()>0 and Duel.IsPlayerCanSpecialSummonMonster(tp,id,SET,TYPE_MONSTER|TYPE_NORMAL,0,0,c:GetOriginalLevel(),RACE_INSECT,ATTRIBUTE_DARK)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and s.filter(chkc,tp) end
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingTarget(s.filter,tp,LOCATION_MZONE,0,1,nil,tp) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
 Duel.SelectTarget(tp,s.filter,tp,LOCATION_MZONE,0,1,1,nil,tp)
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,tp,LOCATION_GRAVE)
end
function s.spop(e,tp)
 local c=e:GetHandler();local tc=Duel.GetFirstTarget()
 if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 or not c:IsRelateToEffect(e) or not tc or not tc:IsRelateToEffect(e) then return end
 local lv=tc:GetOriginalLevel()
 if lv<=0 or not Duel.IsPlayerCanSpecialSummonMonster(tp,id,SET,TYPE_MONSTER|TYPE_NORMAL,0,0,lv,RACE_INSECT,ATTRIBUTE_DARK) then return end
 c:AddMonsterAttribute(TYPE_NORMAL,ATTRIBUTE_DARK,RACE_INSECT,lv,0,0)
 if Duel.SpecialSummonStep(c,0,tp,tp,true,false,POS_FACEUP_DEFENSE) then c:AddMonsterAttributeComplete() end
 Duel.SpecialSummonComplete()
end
