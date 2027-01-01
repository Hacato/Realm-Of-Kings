--Chemicalize Red
local s,id=GetID()
local RACES={RACE_PYRO,RACE_AQUA,RACE_THUNDER}
function s.initial_effect(c)
 local e1=aux.AddEquipProcedure(c,nil,aux.FilterBoolFunction(Card.IsRace,RACE_PYRO))
 e1:SetDescription(aux.Stringid(id,0))
 e1:SetCountLimit(1,id,EFFECT_COUNT_CODE_OATH)
 local e2=Effect.CreateEffect(c)
 e2:SetType(EFFECT_TYPE_EQUIP)
 e2:SetCode(EFFECT_UPDATE_ATTACK)
 e2:SetValue(300)
 c:RegisterEffect(e2)
 local e3=Effect.CreateEffect(c)
 e3:SetType(EFFECT_TYPE_EQUIP)
 e3:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
 e3:SetValue(function(e,re,rp) return rp==1-e:GetHandlerPlayer() end)
 c:RegisterEffect(e3)
 local e4=Effect.CreateEffect(c)
 e4:SetDescription(aux.Stringid(id,1))
 e4:SetCategory(CATEGORY_EQUIP)
 e4:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O)
 e4:SetCode(EVENT_SPSUMMON_SUCCESS)
 e4:SetRange(LOCATION_GRAVE)
 e4:SetProperty(EFFECT_FLAG_DELAY|EFFECT_FLAG_CARD_TARGET,EFFECT_FLAG2_CHECK_SIMULTANEOUS)
 e4:SetCountLimit(1,{id,1})
 e4:SetCondition(s.eqcon)
 e4:SetTarget(s.eqtg)
 e4:SetOperation(s.eqop)
 c:RegisterEffect(e4)
end
s.listed_series={0x1a05}
function s.fire(c,race) return c:IsMonster() and c:IsAttribute(ATTRIBUTE_FIRE) and c:IsRace(race) end
function s.three(tp)
 local g=Duel.GetMatchingGroup(s.fire,tp,LOCATION_GRAVE,0,nil,RACES[1]|RACES[2]|RACES[3])
 if #g<3 then return false end
 local cards={}
 for tc in g:Iter() do cards[#cards+1]=tc end
 for _,p in ipairs(cards) do
  if p:IsRace(RACE_PYRO) then
   for _,a in ipairs(cards) do
    if p~=a and a:IsRace(RACE_AQUA) then
     for _,t in ipairs(cards) do
      if t~=p and t~=a and t:IsRace(RACE_THUNDER) then return true end
     end
    end
   end
  end
 end
 return false
end
function s.eqfilter(c,tp) return c:IsControler(tp) and c:IsFaceup() and c:IsLocation(LOCATION_MZONE) and c:IsRace(RACE_PYRO) end
function s.eqcon(e,tp,eg)
 return not Duel.IsDamageStep() and s.three(tp) and eg:IsExists(s.eqfilter,1,nil,tp)
end
function s.eqtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
 local c=e:GetHandler()
 if chkc then return eg:IsContains(chkc) and s.eqfilter(chkc,tp) end
 if chk==0 then return Duel.GetLocationCount(tp,LOCATION_SZONE)>0 and eg:IsExists(function(tc) return s.eqfilter(tc,tp) and tc:IsCanBeEffectTarget(e) end,1,nil) end
 Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_EQUIP)
 local g=eg:FilterSelect(tp,function(tc) return s.eqfilter(tc,tp) and tc:IsCanBeEffectTarget(e) end,1,1,nil)
 Duel.SetTargetCard(g)
 Duel.SetOperationInfo(0,CATEGORY_EQUIP,c,1,tp,LOCATION_GRAVE)
end
function s.eqop(e,tp)
 local c,tc=e:GetHandler(),Duel.GetFirstTarget()
 if c:IsRelateToEffect(e) and c:IsLocation(LOCATION_GRAVE) and tc and tc:IsRelateToEffect(e) and s.eqfilter(tc,tp) and Duel.GetLocationCount(tp,LOCATION_SZONE)>0 then Duel.Equip(tp,c,tc) end
end
