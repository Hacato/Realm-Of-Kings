--Chemicalize Volshield
local s,id=GetID()
local RACES={RACE_PYRO,RACE_AQUA,RACE_THUNDER}
local MASK=RACE_PYRO|RACE_AQUA|RACE_THUNDER
local STRUCTURE=800000501
function s.initial_effect(c)
 local e1=aux.AddEquipProcedure(c,nil,aux.FilterBoolFunction(Card.IsRace,MASK))
 e1:SetDescription(aux.Stringid(id,0))
 e1:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_EQUIP)
 e2:SetCode(EFFECT_UPDATE_ATTACK)
 e2:SetValue(s.atkval)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetType(EFFECT_TYPE_EQUIP)
 e3:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
 e3:SetValue(1)
 c:RegisterEffect(e3)
 -- The eligible Chemicalize monster scripts provide paired Quick Effects,
 -- sharing their native ignition effects' hard count limit. No generic conversion.
 local e4=Effect.CreateEffect(c)
 e4:SetDescription(aux.Stringid(id,1))
 e4:SetCategory(CATEGORY_EQUIP)
 e4:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O)
 e4:SetCode(EVENT_TO_GRAVE)
 e4:SetRange(LOCATION_GRAVE)
 e4:SetProperty(EFFECT_FLAG_DELAY|EFFECT_FLAG_CARD_TARGET|EFFECT_FLAG_DAMAGE_STEP,EFFECT_FLAG2_CHECK_SIMULTANEOUS)
 e4:SetCountLimit(1,{id,1})
 e4:SetCondition(s.eqcon)
 e4:SetTarget(s.eqtg)
 e4:SetOperation(s.eqop)
 c:RegisterEffect(e4)
end
s.listed_names={STRUCTURE}
s.listed_series={0x1a05}
function s.fire(c,race) return c:IsMonster() and c:IsAttribute(ATTRIBUTE_FIRE) and c:IsRace(race) end
function s.atkval(e,c)
 local tp=e:GetHandlerPlayer()
 local n=0
 for _,r in ipairs(RACES) do
  if Duel.IsExistingMatchingCard(s.fire,tp,LOCATION_GRAVE,0,1,nil,r) then n=n+1 end
 end
 return n*300
end
function s.eqfilter(c) return c:IsFaceup() and c:IsAttribute(ATTRIBUTE_FIRE) and c:IsRace(MASK) end
function s.eqcon(e,tp,eg) return not eg:IsContains(e:GetHandler()) and eg:IsExists(Card.IsCode,1,nil,STRUCTURE) end
function s.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 local c=e:GetHandler()
 if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and s.eqfilter(chkc) end
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and Duel.IsExistingTarget(s.eqfilter,tp,LOCATION_MZONE,0,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)
 Duel.SelectTarget(tp,s.eqfilter,tp,LOCATION_MZONE,0,1,1,nil)
 Duel.SetOperationInfo(0,CATEGORY_EQUIP,c,1,tp,LOCATION_GRAVE)
end
function s.eqop(e,tp)
 local c,tc=e:GetHandler(),Duel.GetFirstTarget()
 if c:IsRelateToEffect(e) and c:IsLocation(LOCATION_GRAVE) and tc and tc:IsRelateToEffect(e) and tc:IsControler(tp) and s.eqfilter(tc) and Duel.GetLocationCount(tp,LOCATION_SZONE)>0 then Duel.Equip(tp,c,tc) end
end
