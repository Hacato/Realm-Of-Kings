--Aura Psychic Armor
local s,id=GetID()
local SET=0xf102
local HERMOS=46232525 -- The Claw of Hermos
local SWORD,BOW,CANNON,HAMMER=19747827,83743222,46354113,10960419
function s.initial_effect(c)
 c:SetUniqueOnField(1,0,id)
 local e=Effect.CreateEffect(c)
 e:SetType(EFFECT_TYPE_ACTIVATE)
 e:SetCode(EVENT_ATTACK_ANNOUNCE)
 e:SetCategory(CATEGORY_SPECIAL_SUMMON)
 e:SetCondition(s.con)
 e:SetCost(s.cost)
 e:SetTarget(s.tg)
 e:SetOperation(s.op)
 c:RegisterEffect(e)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_SINGLE)
 e2:SetCode(EFFECT_TRAP_ACT_IN_HAND)
 e2:SetCondition(function(e) return Duel.GetLP(e:GetHandlerPlayer())<=4000 end)
 c:RegisterEffect(e2)
end
s.listed_series={SET}
s.listed_names={HERMOS}
function s.con(e,tp)
 local a=Duel.GetAttacker()
 return a and a:IsControler(1-tp) and not Duel.GetAttackTarget()
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 local before=Duel.GetLP(tp)
 local lp=before//2
 if chk==0 then return Duel.CheckLPCost(tp,lp) end
 Duel.PayLPCost(tp,lp)
 e:SetLabel(before-Duel.GetLP(tp))
end
function s.can(e,tp,val)
 return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsPlayerCanSpecialSummonMonster(tp,id,SET,TYPE_MONSTER|TYPE_EFFECT,val,val,4,RACE_WARRIOR,ATTRIBUTE_EARTH)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return s.can(e,tp,Duel.GetLP(tp)//2) end
 Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,tp,0)
end
function s.op(e,tp)
 local c=e:GetHandler()
 local val=e:GetLabel()
 if not c:IsRelateToEffect(e) or not Duel.NegateAttack() or not s.can(e,tp,val) then return end
 c:AddMonsterAttribute(TYPE_EFFECT,ATTRIBUTE_EARTH,RACE_WARRIOR,4,val,val)
 if not Duel.SpecialSummonStep(c,0,tp,tp,true,false,POS_FACEUP) then return end
 c:AddMonsterAttributeComplete()
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetCode(EFFECT_SET_ATTACK)
 e1:SetValue(val)
 e1:SetReset(RESET_EVENT|RESETS_STANDARD)
 c:RegisterEffect(e1)
 local e2=e1:Clone()
 e2:SetCode(EFFECT_SET_DEFENSE)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetType(EFFECT_TYPE_IGNITION)
 e3:SetRange(LOCATION_MZONE)
 e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
 e3:SetCountLimit(1)
 e3:SetTarget(s.cptg)
 e3:SetOperation(s.cpop)
 e3:SetReset(RESET_EVENT|RESETS_STANDARD)
 c:RegisterEffect(e3)
 local e4=Effect.CreateEffect(c)
 e4:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O)
 e4:SetRange(LOCATION_MZONE)
 e4:SetCode(EVENT_PHASE+PHASE_BATTLE_START)
 e4:SetCategory(CATEGORY_EQUIP)
 e4:SetCountLimit(1)
 e4:SetTarget(s.eqtg)
 e4:SetOperation(s.eqop)
 e4:SetReset(RESET_EVENT|RESETS_STANDARD)
 c:RegisterEffect(e4)
 Duel.SpecialSummonComplete()
end
function s.cpfilter(c) return c:IsSetCard(SET) and c:IsMonster() end
function s.cptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE) and s.cpfilter(chkc) end
 if chk==0 then return Duel.IsExistingTarget(s.cpfilter,tp,LOCATION_GRAVE,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
 Duel.SelectTarget(tp,s.cpfilter,tp,LOCATION_GRAVE,0,1,1,nil)
end
function s.cpop(e,tp)
 local tc=Duel.GetFirstTarget()
 local c=e:GetHandler()
 if not tc or not tc:IsRelateToEffect(e) or not c:IsRelateToEffect(e) or not c:IsFaceup() then return end
 local e1=Effect.CreateEffect(c)
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetCode(EFFECT_ADD_CODE)
 e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE|EFFECT_FLAG_SINGLE_RANGE)
 e1:SetRange(LOCATION_MZONE)
 e1:SetValue(tc:GetCode())
 e1:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END|RESET_OPPO_TURN)
 c:RegisterEffect(e1)
end
-- Scoped catalog of the four canonical Hermos Fusions and restored Big Bang Dragon Blow.
-- Register stock callbacks locally or call the custom card's own equip function.
-- Extend this catalog when a new Fusion specifically listing The Claw of Hermos is restored.
function s.eqfilter(c)
 return c:IsType(TYPE_FUSION) and c:IsOriginalCode(SWORD,BOW,CANNON,HAMMER,210852418) and c.material_race and not c:IsForbidden()
end
function s.eqtg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and Duel.IsExistingMatchingCard(s.eqfilter,tp,LOCATION_EXTRA,0,1,nil) end
 Duel.SetOperationInfo(0,CATEGORY_EQUIP,nil,1,tp,LOCATION_EXTRA)
end
function s.eqop(e,tp)
 local c=e:GetHandler()
 if not c:IsFaceup() or not c:IsRelateToEffect(e) or Duel.GetLocationCount(tp,LOCATION_SZONE)<=0 then return end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)
 local tc=Duel.SelectMatchingCard(tp,s.eqfilter,tp,LOCATION_EXTRA,0,1,1,nil):GetFirst()
 if not tc then return end
 local mt=tc:GetMetatable()
 if tc:IsOriginalCode(210852418) then
  if mt.equipop then mt.equipop(tc,e,tp,c) end
  return
 end
 if not Duel.Equip(tp,tc,c,true) then return end
 local e1=Effect.CreateEffect(tc)
 e1:SetType(EFFECT_TYPE_SINGLE)
 e1:SetCode(EFFECT_EQUIP_LIMIT)
 e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE)
 e1:SetValue(mt.eqlimit)
 e1:SetLabelObject(c)
 e1:SetReset(RESET_EVENT|RESETS_STANDARD)
 tc:RegisterEffect(e1)
 local code=tc:GetOriginalCode()
 if code==SWORD then
  local e2=Effect.CreateEffect(tc)
  e2:SetType(EFFECT_TYPE_EQUIP)
  e2:SetCode(EFFECT_UPDATE_ATTACK)
  e2:SetValue(1000)
  e2:SetReset(RESET_EVENT|RESETS_STANDARD)
  tc:RegisterEffect(e2)
  local e3=e2:Clone()
  e3:SetValue(mt.atkval)
  tc:RegisterEffect(e3)
  local e4=e3:Clone()
  e4:SetCode(EFFECT_UPDATE_DEFENSE)
  tc:RegisterEffect(e4)
 elseif code==BOW then
  local e2=Effect.CreateEffect(tc)
  e2:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
  e2:SetCode(EVENT_CHAIN_SOLVING)
  e2:SetRange(LOCATION_SZONE)
  e2:SetCountLimit(1)
  e2:SetCondition(mt.negcon)
  e2:SetOperation(mt.negop)
  e2:SetReset(RESET_EVENT|RESETS_STANDARD)
  tc:RegisterEffect(e2)
 elseif code==CANNON then
  local e2=Effect.CreateEffect(tc)
  e2:SetType(EFFECT_TYPE_EQUIP)
  e2:SetCode(EFFECT_EXTRA_ATTACK)
  e2:SetValue(1)
  e2:SetReset(RESET_EVENT|RESETS_STANDARD)
  tc:RegisterEffect(e2)
  local e3=Effect.CreateEffect(tc)
  e3:SetType(EFFECT_TYPE_EQUIP)
  e3:SetCode(EFFECT_PIERCE)
  e3:SetReset(RESET_EVENT|RESETS_STANDARD)
  tc:RegisterEffect(e3)
 elseif code==HAMMER then
  local e2=Effect.CreateEffect(tc)
  e2:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O)
  e2:SetCode(EVENT_BATTLE_START)
  e2:SetRange(LOCATION_SZONE)
  e2:SetCategory(CATEGORY_REMOVE|CATEGORY_DICE)
  e2:SetCondition(mt.rmcon)
  e2:SetTarget(mt.rmtg)
  e2:SetOperation(mt.rmop)
  e2:SetReset(RESET_EVENT|RESETS_STANDARD)
  tc:RegisterEffect(e2)
 end
end
