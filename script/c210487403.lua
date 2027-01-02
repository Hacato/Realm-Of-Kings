--Supreme Queen Dragun
local s,id=GetID()
function s.initial_effect(c)
	--Xyz summon
 Xyz.AddProcedure(c,s.xmat,nil,2,nil,nil,2,nil,nil,s.xcheck)
 c:EnableReviveLimit()
 -- Use the stock procedure, with Queen-only optional material level conversion.
 for _,pe in ipairs({c:GetCardEffect(EFFECT_SPSUMMON_PROC),c:GetCardEffect(946)}) do
  local old=pe:GetOperation()
  pe:SetOperation(function(e,tp,eg,ep,ev,re,r,rp,c,must,og,min,max)
   local mg=e:GetLabelObject()
   if mg and mg:IsExists(s.altmat,1,nil,c,tp) then Duel.RegisterFlagEffect(tp,id,RESET_PHASE+PHASE_END,0,1) end
   return old(e,tp,eg,ep,ev,re,r,rp,c,must,og,min,max)
  end)
 end
	--Indes
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetTargetRange(LOCATION_MZONE,0)
	e1:SetTarget(aux.TargetBoolFunction(Card.IsRace,RACE_DRAGON))
	e1:SetValue(1)
	c:RegisterEffect(e1)
	local e2=e1:Clone()
	e2:SetCode(EFFECT_INDESTRUCTABLE_EFFECT)
	e2:SetValue(s.indval)
	c:RegisterEffect(e2)
	--Detach
	local e3=Effect.CreateEffect(c)
	e3:SetCategory(CATEGORY_TOHAND+CATEGORY_SEARCH+CATEGORY_SPECIAL_SUMMON)
	e3:SetType(EFFECT_TYPE_IGNITION)
	e3:SetRange(LOCATION_MZONE)
	e3:SetCountLimit(1)
	e3:SetCost(s.cost)
 e3:SetTarget(s.tg)
	e3:SetOperation(s.op)
	c:RegisterEffect(e3)
end
function s.altmat(c,xyz,tp)
 return c:IsFaceup() and c:IsControler(tp) and c:IsLocation(LOCATION_MZONE) and c:IsRace(RACE_SPELLCASTER,xyz,SUMMON_TYPE_XYZ|MATERIAL_XYZ,tp) and c:HasLevel() and not c:IsXyzLevel(xyz,8)
end
function s.xmat(c,xyz,sumtype,tp)
 return c:IsXyzLevel(xyz,8) or (Duel.GetFlagEffect(tp,id)==0 and s.altmat(c,xyz,tp))
end
function s.xcheck(g,tp,xyz)
 return g:FilterCount(s.altmat,nil,xyz,tp)<=1
end
function s.indval(e,re,tp)
	return e:GetHandlerPlayer()==1-tp
end
function s.thfilter(c)
	return c:IsRace(RACE_DRAGON) and c:IsAbleToHand()
end
function s.spfilter(c,e,tp)
	return c:IsRace(RACE_DRAGON) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.rescon(sg,e,tp,mg)
 local dr=sg:FilterCount(Card.IsRace,nil,RACE_DRAGON)
 local sc=sg:FilterCount(Card.IsRace,nil,RACE_SPELLCASTER)
 if dr+sc~=#sg or dr>1 or sc>1 then return false end
 if not e:GetHandler():CheckRemoveOverlayCard(tp,#sg,REASON_COST) then return false end
 if dr==1 and sc==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
 return Duel.GetLocationCount(tp,LOCATION_MZONE)>0 and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_DECK,0,1,nil,e,tp)
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
 local c=e:GetHandler()
 local g=c:GetOverlayGroup():Filter(Card.IsRace,nil,RACE_DRAGON|RACE_SPELLCASTER)
 if chk==0 then return aux.SelectUnselectGroup(g,e,tp,1,2,s.rescon,0) end
 local sg=aux.SelectUnselectGroup(g,e,tp,1,2,s.rescon,1,tp,HINTMSG_REMOVEXYZ)
 if #sg==0 then return end
 local dr=sg:IsExists(Card.IsRace,1,nil,RACE_DRAGON)
 local sc=sg:IsExists(Card.IsRace,1,nil,RACE_SPELLCASTER)
 e:SetLabel((dr and 1 or 0)+(sc and 2 or 0))
 Duel.SendtoGrave(sg,REASON_COST)
end
function s.tg(e,tp,eg,ep,ev,re,r,rp,chk)
 if chk==0 then return true end
 if e:GetLabel()==1 then Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
 else Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK) end
end
function s.op(e,tp,eg,ep,ev,re,r,rp)
 local mode=e:GetLabel()
 local c=e:GetHandler()
 if mode==1 then
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
  local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
  if #g>0 then Duel.SendtoHand(g,nil,REASON_EFFECT) Duel.ConfirmCards(1-tp,g) end
 elseif mode==2 or mode==3 then
  if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
  Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
  local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_DECK,0,1,1,nil,e,tp)
  local tc=g:GetFirst()
  if not tc then return end
  if mode==3 then Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
  elseif Duel.SpecialSummonStep(tc,0,tp,tp,false,false,POS_FACEUP) then
   local e1=Effect.CreateEffect(c)
   e1:SetType(EFFECT_TYPE_SINGLE)
   e1:SetCode(EFFECT_DISABLE)
   e1:SetReset(RESET_EVENT+RESETS_STANDARD)
   tc:RegisterEffect(e1)
   local e2=e1:Clone()
   e2:SetCode(EFFECT_DISABLE_EFFECT)
   tc:RegisterEffect(e2)
   Duel.SpecialSummonComplete()
  end
 end
end
